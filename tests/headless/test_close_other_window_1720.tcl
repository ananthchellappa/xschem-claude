# test_close_other_window_1720.tcl -- issue 1720: closing a window that is NOT the current one.
#
# WHAT WAS WRONG. A separate window's close button runs a script that names no context of its own
# accord: the engine decided whether to ask "UNSAVED data: want to exit?" by reading the CURRENT
# context, and the current context follows the pointer onto a canvas. From the main window's canvas
# straight to another window's title bar the main window is still current, so:
#   - that window's own completed, unsaved edit was dropped with no prompt;
#   - a clean window was held back by a prompt naming the main window's cell;
#   - a drag still live in it was lost silently.
# With the tabbed interface on the same button ran `xschem exit closewindow`, which closes the current
# context: the main window's schematic was the one asked about and dropped, and the other window's
# was moved into the main window.
#
# WHAT IS ASSERTED. The close is made the way the title bar makes it: the script `wm protocol
# <toplevel> WM_DELETE_WINDOW` answers is evaluated, while the main window is the current context.
# The prompt is the product's own tk_messageBox call, answered here by a stand-in that records the
# message, the -parent and the context that was current while it was up.
#
#   band T, once with the tabbed interface off and once with it on (rows T0.off .. T6.on):
#     T0  the close script of a separate window names that window
#     T1  the other window has a completed, unsaved edit, the main window is clean; Cancel:
#         one prompt, naming the other window's cell, on the other window; it stays, with its edit
#         and its ~ backup; the main window is still the current context
#     T2  the same, OK: one prompt; the window goes; the cell file is untouched and the ~ backup
#         that held the edit is gone (the user's ruling of 2026-11-28: OK drops the edit, so its ~ too)
#     T3  the other window is clean, the main window has unsaved changes; the stand-in would answer
#         Cancel: nothing is asked, the clean window goes, the main window keeps its edit and its ~
#     T4  the same with the stand-in answering OK: nothing is asked either
#     T5  the other window has a keyboard 'm' move still live; Cancel: one prompt; the window stays,
#         modified, the gesture over, its ~ holding what the screen shows; a per-window setting the
#         drag's end resets (constr_mv) reads reset when that window is entered again
#     T6  the same, OK: one prompt; the window goes; the cell file is untouched and no ~ is left
#   band U -- a context that stays keeps its Tcl side (the close used to bring back what the context
#   left current held when it was last LEFT):
#     U1  a per-window Tcl setting changed in the main window after it was entered survives the
#         close of another window, both windows clean (nothing asked); U1c the same with the other
#         window modified and its prompt cancelled
#     U2  the same for a window's OWN close, cancelled, tabbed interface off and on
#     U3  the same for what Quit runs for the other windows (tabbed interface off) and tabs (on),
#         cancelled at the other one's prompt
#   band X -- the edges of the same repair:
#     X1  a path that names no window asks nothing and closes nothing (the prompt used to be about
#         the current window, for a close that then found nothing to close)
#     X2  while the prompt is up, an Enter on another window's canvas does not take the context away
#     X3  the window that stays after Cancel is not left busy (its semaphore reads 0): another
#         window's close, and its own
#     X4  while the prompt is up the window asked about is current on the C side as on the Tcl side: a
#         per-window setting changed on the Tcl side only reads the same on both
#     X5  the refusal of a path that names no window, and of the main window's path, says what to type
#     X7  with tabs, the main window's first tab closed by path: refused before anything is asked
#     N6  the window the close goes back to is closed while the question is up: xschem lives
#     P5, M4  a posted menu does not take the context from a window with a copy riding the pointer
#     Z1  the saved-geometry file of the test HOME is left as the suite found it
#     X6  (last, it leaves a context nothing can close) a window whose toplevel was destroyed from Tcl:
#         closing it by path from the main window leaves the main window the current context
#   band N -- the close button pressed AGAIN while its prompt is up (a window manager's delete request
#   is not held back by the dialog's grab): the same close script is evaluated from inside the prompt.
#     N1  another window's close, OK and Cancel; N2 a window's own close, OK and Cancel: ONE prompt,
#         and the window goes or stays by its answer (the nested call used to ask again, close the
#         window and free its context under the call that was waiting)
#   band M -- a menu of a separate window acts on that window (tabbed interface off and on):
#     M1  File > Close schematic picked in the other window's own menu while the main window is
#         current, Cancel: posting the menu makes that window current; one prompt, naming its cell,
#         on it; it stays and the main window keeps its sheet
#     M2  the same, OK: that window goes, the main window keeps its sheet (it used to be the main
#         window's sheet that was dropped, unasked, and the other window's moved into it)
#     M3  a menu that had a -postcommand of its own (Edit) makes the window current too and keeps it
#
# THE USER'S RULINGS OF 2026-11-28 (https://claude.ai/artifact/Mc4pfEu5VKddoDQdfVphRd), built in a
# second pass; every band below is red on the tree as the first pass left it (a88a9405f) except
# the legs that hold what was already so: the Cancel legs of band B, rows B4, B5, B5.deep, B5.same,
# B6, B7, B8, N4, Y5, Y8, Y9, Q5, Q6 and the fixture legs (names ending in .f). Those are guards: each is red with the line it holds
# taken out of the repair.
#   band B -- OK at the question drops the ~ files that hold the edit (rows T2 and T6 for a separate
#   window's close button):
#     B1  a tab's close (OK and Cancel); B2 `xschem exit closewindow` of the main window with another
#     window to move in, tabbed interface off and on; B3 what Quit runs for the other windows and
#     tabs; B4 a ~ this session did not write stays where it is (issue 1486); B5 a ~ another open
#     window or tab still relies on stays (the main window keeps its edit through a descend and
#     return; B5.deep the same from one level down; B5.same two windows on one cell); B6 a ~
#     beside a clean level above, not this session's, stays; B7 with the autosave off at close
#     the level above is named too and its ~ goes, as with the autosave on (issue 1959); B8 Ctrl-W in a tab opened on an
#     instance of an edited sheet asks nothing (issue 2077) and leaves that sheet's ~
#   band H -- the question names the cells that hold the edits (issue 1783 item 5):
#     H1  a window on a sheet, edited, then descended into a clean child: the parent is named, and OK
#         removes the parent's ~; H2 both levels edited: both named, the one on screen first, and
#         both ~ files go at OK and stay at Cancel
#   band Q -- Quit asks about each sheet once, and a Cancel anywhere keeps what was not yet agreed
#   (issue 1783 item 1):
#     Q1  Quit pressed in a separate window, three modified sheets, Cancel at the next question;
#     Q1b the same with OK everywhere (xschem exits); Q2 pressed in the main window; Q3 pressed on a
#     tab; Q4 Yes and a save that does not happen stops the quit; Q5 the current window changed
#     while the ASE-L prompt was up: nothing is taken as answered; Q6 a busy context stops the quit
#   band C -- the main window's close button with a separate window current (tabbed interface on;
#   with it off the button's script already switched to the main window):
#     C1  Cancel and C2 OK: the question is about the main window's sheet, on the main window;
#     C3  with tabs, about the tab in front, Cancel and OK
#   band P -- a menu of the main window acts on the main window: P1 P2 File > Close schematic with a
#     separate window current, tabbed interface off and on; P3 with tabs the tab in front; P4 a menu
#     that had a -postcommand keeps it
#   band Y -- a key acts on the window it is typed in:
#     Y1  Ctrl-A typed in a second window while the main window is current selects in the second;
#     Y2  Ctrl-W there asks about the second window's sheet (it used to drop the main window's,
#         unasked); Y3 a key typed in the main window while a separate window is current reaches the
#         tab in front; Y4 the key runs with the settings of the window it is typed in; Y5 (holds
#         what was so) while a prompt is up a key from another canvas does not take the context away;
#     Y6  a key bound on the canvas itself (it never reaches the engine's event entry) runs with the
#         window it is typed in current; Y7 Ctrl-A delivered by Tk; Y8 the pointer still decides
#         while it rests inside the current window's canvas; Y9 a key does not take the context
#         away from a window with a copy up; Y10 where the binding tag stands
#   band F -- the main canvas shows the tab in front (found while building the rulings): F1 the
#     pointer coming back onto the main window from a separate window makes the tab in front
#     current, not the first tab; F2 an Expose of the main canvas leaves the tab in front in front;
#     F3 an Expose of a separate window while a tab is current comes back to that tab; F4 a
#     separate window that takes a closed tab's path is not taken for the tab in front
#     F5 F6 a tab the tab menu only looked at is not taken for the tab in front; F7 nor after
#     the menu's Close answered Cancel; F8 a tab that was drawn after such a look is
#
# RED FIRST: run with the base's binary (the commit before the repair) every row of bands T, U and of
# X1, X2 is red except T0.off (that script was already the one asserted) and the fixture legs, whose
# names end in .f and which say what the fixture was, not what the product owes. Bands N and M and
# row X5 are red on the first repair (before the close pass); X3, X4 and X6 each hold one line of it
# and are red with that line taken out. The breaks made on purpose are in
# doc/claude/backlog_1128_batch/receipts/B-fix.md and B2-fix.md.
#
# NOT HERE: the main window's close button, Quit, `destroy_all` and a tab's Close were measured with
# the tabbed interface off and on and are written down in the receipt above; the current window's
# own close is band K of test_drag_abort_backup_1716.tcl.
#
# HERMETIC FIXTURE: every cell this suite loads or writes is a copy under its own scratch directory
# (the same shape as test_drag_abort_backup_1716.tcl: an explicit XSCHEM_LIBRARY_DEFS names the copy).
#
# DISPLAY ARM ONLY: a window's close button, its prompt and a live drag need Tk. From the repo ROOT:
#   tests/headless/run_suites.sh test_close_other_window_1720
#   tests/headless/run_suites.sh --nogui test_close_other_window_1720     (prints skip: and passes)

source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
    global fail npass
    if {$got eq $exp} { incr npass; puts "ok: $name" } \
    else { incr fail; puts "FAIL: $name -- got {$got} want {$exp}" }
}
## a band runs in its own catch: an error in one is a counted FAIL that names it
proc band {name body} {
    if {[catch {uplevel #0 $body} e]} {
        incr ::fail
        puts "FAIL: band $name ABORTED -- $e"
        puts $::errorInfo
    }
}

if {[info commands winfo] eq {} || ![winfo exists .drw]} {
    puts "skip: T0-T6 (tabbed interface off and on), U1, U1c, U2, U3, X1-X6, N1, N2, M1-M3, B1-B4, H1, H2,\
          B5-B8, Q1-Q6, C1-C3, P1-P4, Y1-Y10, F1-F8, N4, N5, N6, X7, P5, M4, Z1 -- a window's close button, its prompt, its menus, a key typed in\
          it and a live drag need a display; this suite runs on the display arm"
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: SKIP (no X)"
    flush stdout
    exit 0
}

set REPO [file normalize [file join [file dirname [info script]] .. ..]]
set SC   [test_scratch cow1720]
set SRCL [file join $REPO sky130A xschem_libs sky130_tests_ase]
set LIB  [file join $SC lib]
set TL   [file join $LIB sky130_tests_ase]
foreach c {tb_bandgap bandgap bandgap_opamp lvnand} {
    foreach {k ext} {schematic sch symbol sym} {
        file mkdir [file join $TL $c $k]
        file copy [file join $SRCL $c $k $c.$ext] [file join $TL $c $k $c.$ext]
    }
}
file copy [file join $SRCL library.tag] [file join $TL library.tag]
set DEFS [file join $LIB library.defs]
set fd [open $DEFS w]
puts $fd "DEFINE sky130_tests_ase $TL"
foreach l {sky130_fd_pr sky130_tests sky130_stdcells stdcells} {
    puts $fd "DEFINE $l [file join $REPO sky130A xschem_libs $l]"
}
puts $fd "DEFINE devices [file join $REPO xschem_library devices]"
close $fd
proc fixture_paths {} {
    set ::XSCHEM_LIBRARY_DEFS $::DEFS
    set ::XSCHEM_LIBRARY_PATH [file join $::REPO xschem_library devices]
    catch {set_paths}
}
set TB  [file join $TL tb_bandgap schematic tb_bandgap.sch]
set BG  [file join $TL bandgap schematic bandgap.sch]
set TBB [file join $TL tb_bandgap schematic tb_bandgap~.sch]
set BGB [file join $TL bandgap schematic bandgap~.sch]
set BO  [file join $TL bandgap_opamp schematic bandgap_opamp.sch]
set BOB [file join $TL bandgap_opamp schematic bandgap_opamp~.sch]
set LV  [file join $TL lvnand schematic lvnand.sch]
set LVB [file join $TL lvnand schematic lvnand~.sch]

## the rc the user runs with: fluid editing, the keyboard 'm' move, the autosaved ~ backup
set launch_library_manager 0
source [file join $REPO sky130A cadence_style_rc]
catch {destroy .libmgr}
fixture_paths
## a crash-recovery offer can never block a load here
proc ::xschem_recover_backup {args} { return 0 }
## The saved-geometry file as the suite found it. xschem stores a window's place there under its
## schematic's name when the window closes and when xschem exits, and opens the next window of
## that name at the stored place; the suites of one run share the test HOME. The main window
## pinned at +0+0 below would be stored as `untitled.sch` at exit, and every later suite's main
## window, and the untitled windows it opens, would start there. The file is put back at the end
## (row Z1).
set ::cow_geom_file [file join $::USER_CONF_DIR geometry]
set ::cow_geom0 {0 {}}
if {[file exists $::cow_geom_file]} {
    set gfd [open $::cow_geom_file]; set ::cow_geom0 [list 1 [read $gfd]]; close $gfd
}
proc geom_now {} {
    if {![file exists $::cow_geom_file]} { return {0 {}} }
    set gfd [open $::cow_geom_file]; set r [list 1 [read $gfd]]; close $gfd
    return $r
}
wm geometry . 900x700+0+0; update

## THE USER'S ANSWER. The product's own prompt is a tk_messageBox call; this stand-in records
## {message parent context-current-while-it-was-up} and answers $::ANS. $::MBHOOK, when set, runs
## while the prompt is "up" (row X2).
rename ::tk_messageBox ::cow_real_mb
set ::MB {}; set ::ANS cancel; set ::MBHOOK {}
proc ::tk_messageBox {args} {
    set p {}; catch {set p [dict get $args -parent]}
    set m {}; catch {set m [dict get $args -message]}
    if {$::MBHOOK ne {}} { uplevel #0 $::MBHOOK }
    lappend ::MB [list $m $p [xschem get current_win_path]]
    return $::ANS
}

proc md5f {f} { if {![file exists $f]} { return - }; return [lindex [exec md5sum $f] 0] }
proc ixy {n} { lrange [xschem instance_coord $n] 2 3 }
proc ibb {n} { lrange [lindex [split [xschem instance_bbox $n] \n] 0] 1 4 }
## p2's place and the wire count as the file $f records them ({- -}: no file)
proc filed {f} {
    if {![file exists $f]} { return {- -} }
    set fd [open $f r]; set t [read $fd]; close $fd
    set p -
    if {[regexp {\nC \{devices/opin\} (\S+) (\S+) \S+ \S+ \{name=p2 } $t -> px py]} { set p [list $px $py] }
    list $p [regexp -all -line {^N } $t]
}
set BG_MD5 [md5f [file join $SRCL bandgap schematic bandgap.sch]]
set TB_MD5 [md5f [file join $SRCL tb_bandgap schematic tb_bandgap.sch]]
## p2's place on the unedited bandgap sheet, as its file records it
set BG_P0 [lindex [filed [file join $SRCL bandgap schematic bandgap.sch]] 0]
## the wire counts of the two sheets as LOADED (a load splits wires at connections, so the count is
## not the file's): ::TB_W0 is read by reset_all, ::BG_W0 by second, each before any edit
set TB_W0 -; set BG_W0 -

## the tabbed interface switched as View > Tabbed interface switches it (nothing else is open then)
proc tabbed {v} { set ::tabbed_interface $v; setup_tabbed_interface; update }
## everything closed, the main window on a pristine tb_bandgap, the fixture's files pristine
proc reset_all {} {
    set ::ANS ok; set ::MBHOOK {}
    catch {xschem new_schematic switch .drw}; update
    foreach w [xschem windows] {
        set c [lindex $w 0]
        if {$c eq {.drw}} continue
        catch { xschem new_schematic switch $c; xschem set_modify 0; xschem new_schematic destroy $c {} }
        update
    }
    catch {xschem new_schematic switch .drw}; update
    while {[xschem get currsch] > 0} { xschem go_back 0 }
    xschem clear force
    foreach f [list $::TBB $::BGB $::BOB $::LVB] { file delete -force $f }
    file copy -force [file join $::SRCL bandgap schematic bandgap.sch] $::BG
    file copy -force [file join $::SRCL tb_bandgap schematic tb_bandgap.sch] $::TB
    file copy -force [file join $::SRCL bandgap_opamp schematic bandgap_opamp.sch] $::BO
    file copy -force [file join $::SRCL lvnand schematic lvnand.sch] $::LV
    set ::autosave_backup 1; set ::AS {}; set ::ASANS {}
    xschem load $::TB; update
    set ::TB_W0 [xschem get wires]
    set ::MB {}
}
## a completed edit in the current window: one wire, far from everything
proc edit {} { xschem wire 2000 2000 2100 2000; update }

set ::EVT [expr {[clock milliseconds] & 0x3fffffff}]
proc evt {} { incr ::EVT 700 }
proc w2s {x y} {
    list [expr {int(($x + [xschem get xorigin]) / [xschem get zoom])}] \
         [expr {int(($y + [xschem get yorigin]) / [xschem get zoom])}]
}
proc kev_motion {px py {st 0}} { event generate $::KW <Motion> -x $px -y $py -state $st -when now }
proc kev_press {px py} { event generate $::KW <ButtonPress-1> -x $px -y $py -state 0 -time [evt] -when now }
proc kev_release {px py} { event generate $::KW <ButtonRelease-1> -x $px -y $py -state 256 -time [evt] -when now }
proc kev_key {k px py} {
    event generate $::KW <KeyPress-$k> -x $px -y $py -when now
    event generate $::KW <KeyRelease-$k> -x $px -y $py -when now
}
## l1 p2 p4 of the bandgap sheet on the canvas $::KW, moved by the keyboard 'm' in four motions and
## left LIVE (the gesture of test_drag_abort_backup_1716.tcl's klive). Returns p2's place before the
## move, or {} with no click point on l1.
proc klive {} {
    xschem zoom_full; update; xschem redraw; update
    event generate $::KW <Enter> -x 400 -y 300 -when now; focus -force $::KW; update
    lassign [ibb l1] x1 y1 x2 y2
    set hit {}
    foreach {fx fy} {0.5 0.5 0.5 0.9 0.5 0.95 0.2 0.9 0.8 0.9 0.5 0.1 0.1 0.5 0.9 0.5} {
        lassign [w2s [expr {$x1 + ($x2 - $x1) * $fx}] [expr {$y1 + ($y2 - $y1) * $fy}]] px py
        xschem unselect_all; update
        kev_motion $px $py; kev_press $px $py; kev_release $px $py; update
        if {[xschem get lastsel] == 1 && [lindex [xschem selected_set] 0] eq {l1}} { set hit [list $px $py]; break }
    }
    xschem unselect_all; update
    if {$hit eq {}} { return {} }
    lassign $hit px py
    foreach n {l1 p2 p4} { xschem select instance $n fast }
    update
    set p0 [ixy p2]
    kev_motion $px $py; update
    kev_key m $px $py
    update
    for {set k 1} {$k <= 4} {incr k} { kev_motion [expr {$px + 6 * $k}] [expr {$py + 4 * $k}] 0; update }
    return $p0
}
## a second window on bandgap.sch; returns its canvas, and leaves it the current context
proc second {} {
    xschem new_schematic create_window {} $::BG; update
    set k [xschem get current_win_path]
    if {[winfo exists $k]} { wm geometry [winfo toplevel $k] 900x700+0+0; update }
    set ::KW $k
    set ::BG_W0 [xschem get wires]
    return $k
}
## the close button of canvas $k's window: the script the window manager's delete request runs
proc press_close {k} {
    set proto [string trim [wm protocol [winfo toplevel $k] WM_DELETE_WINDOW]]
    if {[catch {uplevel #0 $proto} e]} { return "ERR: $e" }
    update
    return {}
}
## what the prompts said: {count {cell-in-the-message parent context}...}
proc asked {} {
    set r [list [llength $::MB]]
    foreach m $::MB { lappend r [list [lindex [split [lindex $m 0] :] 0] [lindex $m 1] [lindex $m 2]] }
    return $r
}
## the main window: {current context, its sheet, its modified flag, other windows and tabs left}
proc mainst {} {
    list [xschem get current_win_path] [file tail [xschem get schname]] [xschem get modified] \
         [xschem new_schematic ntabs]
}

if {[catch {

# ================================================================================================
# Helpers of the bands for the user's rulings of 2026-11-28 (B, H, Q, C, P, Y, F) and of rows N4, N5.
# ================================================================================================
## a tab on $f in the main window (tabbed interface on); returns its path and leaves it current
proc tab2 {f} {
    xschem new_schematic create {} $f; update
    return [xschem get current_win_path]
}
## a separate window on $f whatever the interface; returns its canvas and leaves it current
proc win2 {f} {
    xschem new_schematic create_window {} $f; update
    set k [xschem get current_win_path]
    if {[winfo exists $k]} { wm geometry [winfo toplevel $k] 900x700+0+0; update }
    set ::KW $k
    return $k
}
## the files that are there, of the four ~ this suite can make: a list of b(andgap) t(b_bandgap)
## o(pamp) l(vnand)
proc baks {} {
    set r {}
    foreach {n f} [list b $::BGB t $::TBB o $::BOB l $::LVB] { if {[file exists $f]} { lappend r $n } }
    return $r
}
## Quit's own question (hierarchy_close asks through ask_save): recorded {text-up-to-the-quote
## context} and answered $::ASANS ({} is Cancel, yes saves, anything else is No)
## Issue 1978: Quit asks about EVERY sheet with this question now, one after the other; a row
## that answers them differently gives the answers in turn in $::ASLIST (the word `cancel` is
## Cancel), and when that list is used up, or was never set, every question gets $::ASANS.
## ::ASOVER: the window each question came up over (the box is a transient of the window of the
## context that is current when it is asked, `xschem get topwindow`, as the engine's box is)
rename ::ask_save ::cow_real_ask_save
set ::AS {}; set ::ASANS {}; set ::ASLIST {}; set ::ASOVER {}
proc ::ask_save {args} {
    set cell {}
    regexp {"([^"]*)"} [lindex $args 0] -> cell
    lappend ::AS [list $cell [xschem get current_win_path]]
    lappend ::ASOVER [xschem get topwindow]
    if {[llength $::ASLIST]} {
        set a [lindex $::ASLIST 0]; set ::ASLIST [lrange $::ASLIST 1 end]
        return [expr {$a eq "cancel" ? {} : $a}]
    }
    return $::ASANS
}
## the main window's sheet and its modified flag, whichever window is current
proc mainst_of_main {} {
    set old [xschem get current_win_path]
    xschem new_schematic switch .drw; update
    set r [list [file tail [xschem get schname]] [xschem get modified]]
    xschem new_schematic switch $old; update
    return $r
}
## what the stand-in of tk_messageBox was asked, whole: {names-before-the-colon parent context}...
proc asked_names {} {
    set r {}
    foreach m $::MB { lappend r [list [lindex [split [lindex $m 0] :] 0] [lindex $m 1] [lindex $m 2]] }
    return $r
}
## the tab in front in the main window, as the engine records it (? on a build without the getter)
proc frontwin {} {
    if {[catch {xschem get drw_front_win} r] || $r eq {}} { return ? }
    return $r
}
## the real pointer, put where no canvas is (a key typed in a window acts on that window unless
## the pointer rests in the current window's canvas: the rows below say where the pointer is)
proc park {} { event generate . <Motion> -warp 1 -x 1700 -y 1000; update; update }
## the real pointer into canvas $c: the server's own Enter makes its window current
proc into {c {x 400} {y 300}} {
    raise [winfo toplevel $c]; update
    event generate $c <Motion> -warp 1 -x $x -y $y; update; update
}
## the widget under the real pointer ({} over no window of ours)
proc under {} { winfo containing [winfo pointerx .] [winfo pointery .] }
## Quit's `exit`, counted and not obeyed (rows that let a quit go through)
set ::EXITED 0
proc fake_exit {on} {
    if {$on} { rename ::exit ::cow_real_exit; proc ::exit {args} { incr ::EXITED } } \
    else { rename ::exit {}; rename ::cow_real_exit ::exit }
}
## a key through a canvas, as the canvas's own binding hands it to the engine
proc typed {canvas keysym {state 0}} {
    xschem callback $canvas 2 400 300 $keysym 0 0 $state
    xschem callback $canvas 3 400 300 $keysym 0 0 $state
    update
}
## how many objects the context $c has selected, read without leaving the current context for good
proc nsel {c} {
    set old [xschem get current_win_path]
    xschem new_schematic switch $c; update
    set n [xschem get lastsel]
    xschem new_schematic switch $old; update
    return $n
}
proc unsel {c} {
    set old [xschem get current_win_path]
    xschem new_schematic switch $c; update
    xschem unselect_all; update
    xschem new_schematic switch $old; update
}

# ================================================================================================
# T -- issue 1720's table, the tabbed interface off and on
# ================================================================================================
foreach {tb tname} {0 off 1 on} {
band T.$tname {
    ## T0: what the button runs
    reset_all; tabbed $tb
    set k [second]
    check "T0.$tname the close script of a separate window names that window, with the tabbed\
           interface $tname (window made: [winfo exists $k])" \
        [string trim [wm protocol [winfo toplevel $k] WM_DELETE_WINDOW]] "if {\[window_is_viewer $k\] || !\[quit_second_press\]} {xschem new_schematic destroy $k {}}"

    ## T1 T2: the other window has a completed, unsaved edit; the main window is clean and current
    foreach {row ans} {T1 cancel T2 ok} {
        reset_all; tabbed $tb
        set k [second]; set top [winfo toplevel $k]
        edit
        set pre [list [xschem get modified] [lindex [filed $BGB] 1]]
        xschem new_schematic switch .drw; update
        lappend pre {*}[mainst]
        set ::MB {}; set ::ANS $ans
        set err [press_close $k]
        set got [list $err [asked] [winfo exists $top] [mainst] [md5f $BG] [filed $BGB]]
        if {$ans eq "cancel"} {
            xschem new_schematic switch $k; update
            lappend got [list [xschem get current_win_path] [xschem get modified] [xschem get wires]]
            set want [list {} [list 1 [list bandgap.sch $top $k]] 1 {.drw tb_bandgap.sch 0 1} $BG_MD5 \
                [list $BG_P0 [expr {$BG_W0 + 1}]] [list $k 1 [expr {$BG_W0 + 1}]]]
            set says "ONE prompt, naming the other window's cell, on that window; Cancel: it stays, with its\
                edit and its ~; the main window is still current and clean; the cell file is untouched"
        } else {
            set want [list {} [list 1 [list bandgap.sch $top $k]] 0 {.drw tb_bandgap.sch 0 0} $BG_MD5 {- -}]
            set says "ONE prompt, naming the other window's cell, on that window; OK: the window goes, the\
                main window is current and clean, the cell file is untouched and the ~ that held the edit\
                is gone with it (the user's ruling of 2026-11-28)"
        }
        check "$row.$tname tabbed interface $tname, another window's unsaved edit, the MAIN window current, that\
               window's close button: $says (fixture: its modified/~ wires, then current/sheet/modified/others\
               before the press: $pre)" $got $want
        check "$row.$tname.f the fixture was the issue's: the other window modified with its edit in the ~, the\
               main window current and clean" $pre [list 1 [expr {$BG_W0 + 1}] .drw tb_bandgap.sch 0 1]
    }

    ## T3 T4: the other window is clean; the main window has unsaved changes and is current
    foreach {row ans} {T3 cancel T4 ok} {
        reset_all; tabbed $tb
        edit
        set k [second]; set top [winfo toplevel $k]
        set pre [list [xschem get modified]]
        xschem new_schematic switch .drw; update
        lappend pre {*}[mainst]
        set ::MB {}; set ::ANS $ans
        set err [press_close $k]
        check "$row.$tname tabbed interface $tname, a CLEAN other window, the main window current with unsaved\
               changes, that window's close button (a prompt would be answered $ans): nothing is asked, the\
               window goes, the main window is current, still modified with its edit, its ~ holds the edit,\
               both cell files untouched (err/prompts/window/main/wires/tb file/tb~ wires/bg file/bg~)" \
            [list $err [asked] [winfo exists $top] [mainst] [xschem get wires] [md5f $TB] \
                 [lindex [filed $TBB] 1] [md5f $BG] [file exists $BGB]] \
            [list {} 0 0 {.drw tb_bandgap.sch 1 0} [expr {$TB_W0 + 1}] $TB_MD5 [expr {$TB_W0 + 1}] $BG_MD5 0]
        check "$row.$tname.f the fixture was the issue's: the other window clean, the main window current and\
               modified" $pre {0 .drw tb_bandgap.sch 1 1}
    }

    ## T5 T6: the other window has a keyboard 'm' move still live; the main window is clean and current
    foreach {row ans} {T5 cancel T6 ok} {
        reset_all; tabbed $tb
        set k [second]; set top [winfo toplevel $k]
        set p0 [klive]
        if {$p0 eq {}} { check "$row.$tname a click point on l1 was found in the window" 0 1; continue }
        set plive [ixy p2]
        set pre [list [expr {[xschem get ui_state] & 32}] [xschem get modified] [file exists $BGB] \
            [expr {$plive ne $p0}]]
        ## a per-window setting the drag's end resets, set where a constrained move sets it
        set ::constr_mv 1
        xschem new_schematic switch .drw; update
        lappend pre {*}[mainst]
        set ::MB {}; set ::ANS $ans
        set err [press_close $k]
        set got [list $err [asked] [winfo exists $top] [mainst] [md5f $BG] [filed $BGB]]
        if {$ans eq "cancel"} {
            xschem new_schematic switch $k; update
            lappend got [list [xschem get current_win_path] [xschem get modified] \
                [expr {[xschem get ui_state] & 32}] [ixy p2] $::constr_mv]
            set want [list {} [list 1 [list bandgap.sch $top $k]] 1 {.drw tb_bandgap.sch 0 1} $BG_MD5 \
                [list $plive $BG_W0] [list $k 1 0 $plive 0]]
            set says "ONE prompt, naming that window's cell, on that window; Cancel: it stays, modified, the\
                gesture over, the shapes where the screen had them and in its ~, constr_mv reset there; the\
                main window is still current and clean"
        } else {
            set want [list {} [list 1 [list bandgap.sch $top $k]] 0 {.drw tb_bandgap.sch 0 0} $BG_MD5 {- -}]
            set says "ONE prompt, naming that window's cell, on that window; OK: the window goes, the cell file\
                is untouched and no ~ is left (the drag's end wrote one, row T5; OK drops it); the main window\
                is current and clean"
        }
        check "$row.$tname tabbed interface $tname, a keyboard 'm' move left LIVE in another window, the MAIN\
               window current, that window's close button: $says (fixture: STARTMOVE/modified/~/moved, then\
               current/sheet/modified/others before the press: $pre)" $got $want
        check "$row.$tname.f the fixture was the issue's: the drag live and the sheet reading clean with no ~,\
               the shapes moved on screen, the main window current and clean" \
            $pre {32 0 0 1 .drw tb_bandgap.sch 0 1}
    }
}
}

# ================================================================================================
# U -- the context that was current comes back whole
# ================================================================================================
band U {
    ## U1: nothing to ask about (both windows clean), so the only thing the close can change in the
    ## main window is what it brings back. U1c: the other window modified, the prompt cancelled.
    foreach {row dirty ans nask} {U1 0 ok 0 U1c 1 cancel 1} {
        reset_all; tabbed 0
        set k [second]; set top [winfo toplevel $k]
        if {$dirty} { edit }
        ## search_value is one of the settings kept per window (tctx::global_list, xschem.tcl); the
        ## other window gets a value of its own before it is left
        set ::search_value other1720
        xschem new_schematic switch .drw; update
        set keep [expr {[lsearch -exact $tctx::global_list search_value] >= 0}]
        set ::search_value cow1720
        set ::MB {}; set ::ANS $ans
        set err [press_close $k]
        set got [list $keep $err [lindex [asked] 0] [winfo exists $top] [xschem get current_win_path] $::search_value]
        set want [list 1 {} $nask $dirty .drw cow1720]
        if {$dirty && [winfo exists $top]} {
            ## the window that stayed still has ITS value, not the main window's
            xschem new_schematic switch $k; update
            lappend got [xschem get current_win_path] $::search_value
            set ::search_value {}
            xschem new_schematic switch .drw; update
        } elseif {$dirty} { lappend got - - }
        if {$dirty} { lappend want $k other1720 }
        check "$row a per-window setting changed in the main window after it was entered survives another\
               window's close button ([expr {$dirty ? "that window modified, the prompt answered $ans, and the\
               window that stays still has its own value" : "both windows clean"}]):\
               (kept per window/err/prompts/window left/current/the setting[expr {$dirty ? "/the other window, its value" : ""}])" \
            $got $want
        set ::search_value {}
    }
    ## U2: the same for a window's OWN close, cancelled: the window that stays is the current one
    foreach {tb tname} {0 off 1 on} {
        reset_all; tabbed $tb
        set k [second]; set top [winfo toplevel $k]
        edit
        set ::search_value cow1720
        set ::MB {}; set ::ANS cancel
        set err [press_close $k]
        check "U2.$tname tabbed interface $tname, a window's own close button, cancelled: a per-window setting\
               changed in it since it was entered is still there (err/prompts/window/current/the setting)" \
            [list $err [asked] [winfo exists $top] [xschem get current_win_path] $::search_value] \
            [list {} [list 1 [list bandgap.sch $top $k]] 1 $k cow1720]
        set ::search_value {}
    }
    ## U3: the same for what Quit runs for the OTHER windows and tabs (xschem new_schematic
    ## destroy_all, as quit_xschem calls it), cancelled at the other one's prompt: windows with the
    ## tabbed interface off (destroy_all_windows), tabs with it on (destroy_all_tabs)
    foreach {tb tname what} {0 off window 1 on tab} {
        reset_all; tabbed $tb
        xschem new_schematic create {} $BG; update
        set k [xschem get current_win_path]
        edit
        xschem new_schematic switch .drw; update
        set ::search_value cow1720
        set ::MB {}; set ::ANS cancel
        set r [xschem new_schematic destroy_all]; update
        check "U3.$tname tabbed interface $tname, Quit's closing of the others, cancelled at a modified $what's\
               prompt: a per-window setting changed in the main window since it was entered is still there\
               (others left/prompts/current/the setting)" \
            [list $r [lindex [asked] 0] [xschem get current_win_path] $::search_value] \
            [list 1 1 .drw cow1720]
        set ::search_value {}
    }
}

# ================================================================================================
# X -- the edges of the same repair
# ================================================================================================
band X {
    ## X1: a path that names no window
    reset_all; tabbed 0
    edit
    set k [second]; set top [winfo toplevel $k]
    xschem new_schematic switch .drw; update
    set ::MB {}; set ::ANS ok
    set r [xschem new_schematic destroy .x9.drw {}]; update
    check "X1 'xschem new_schematic destroy' of a path that names no window, the main window current with\
           unsaved changes: nothing is asked and nothing is closed (answer/prompts/the real window/main)" \
        [list $r [asked] [winfo exists $top] [mainst]] [list 1 0 1 {.drw tb_bandgap.sch 1 1}]

    ## X2: the prompt is up for the window being closed; the pointer enters the main canvas
    reset_all; tabbed 0
    set k [second]; set top [winfo toplevel $k]
    edit
    xschem new_schematic switch .drw; update
    set ::mouse_follows_focus 1
    set ::x2 {}
    set ::MBHOOK {
        lappend ::x2 [xschem get current_win_path]
        event generate .drw <Enter> -x 300 -y 300 -when now
        lappend ::x2 [xschem get current_win_path]
    }
    set ::MB {}; set ::ANS cancel
    set err [press_close $k]
    set ::MBHOOK {}
    check "X2 while another window's prompt is up, an Enter on the main canvas does not take the context away:\
           the context is the window being closed before and after the Enter, and the main window is current\
           again once the prompt is answered (err/prompts/context before+after the Enter/window/main)" \
        [list $err [lindex [asked] 0] $::x2 [winfo exists $top] [mainst]] \
        [list {} 1 [list $k $k] 1 {.drw tb_bandgap.sch 0 1}]

    ## X3: Cancel leaves nothing held. A window left with its semaphore raised refuses every event
    ## and every switch away from it.
    foreach who {other own} {
        reset_all; tabbed 0
        set k [second]; set top [winfo toplevel $k]
        edit
        if {$who eq "other"} { xschem new_schematic switch .drw; update }
        set cur [xschem get current_win_path]
        set ::MB {}; set ::ANS cancel
        set err [press_close $k]
        set s0 [list [xschem get current_win_path] [xschem get semaphore]]
        xschem new_schematic switch $k; update
        check "X3.$who Cancel at the prompt of [expr {$who eq "other" ? "ANOTHER window's" : "a window's OWN"}] close\
               button: the window that stays is not left busy, nor is the one that was current\
               (err/prompts/window/current+its semaphore after the close/the window that stayed+its semaphore)" \
            [list $err [lindex [asked] 0] [winfo exists $top] $s0 [list [xschem get current_win_path] [xschem get semaphore]]] \
            [list {} 1 1 [list $cur 0] [list $k 0]]
    }

    ## X4: the switch to the window asked about is whole: the C side follows the Tcl side, as after
    ## any switch to it. intuitive_interface is kept per window and pushed to C by housekeeping_ctx
    ## (xschem.tcl); the other window gets a Tcl-side value its C side does not have yet.
    reset_all; tabbed 0
    set k [second]; set top [winfo toplevel $k]
    edit
    set v0 [xschem get intuitive_interface]
    set v1 [expr {$v0 ? 0 : 1}]
    set ::intuitive_interface $v1
    set pre [list [expr {[lsearch -exact $tctx::global_list intuitive_interface] >= 0}] [xschem get intuitive_interface]]
    xschem new_schematic switch .drw; update
    set main [list [xschem get intuitive_interface] $::intuitive_interface]
    set ::x4 {}
    set ::MBHOOK { lappend ::x4 [xschem get current_win_path] [xschem get intuitive_interface] $::intuitive_interface }
    set ::MB {}; set ::ANS cancel
    set err [press_close $k]
    set ::MBHOOK {}
    check "X4 while another window's prompt is up that window is current on the C side as on the Tcl side: a\
           per-window setting it holds on the Tcl side only reads the same on both, and the main window has\
           its own again afterwards (err/prompts/context+C+Tcl while the prompt is up/current+C+Tcl after)" \
        [list $err [lindex [asked] 0] $::x4 [list [xschem get current_win_path] [xschem get intuitive_interface] $::intuitive_interface]] \
        [list {} 1 [list $k $v1 $v1] [list .drw {*}$main]]
    check "X4.f the fixture: the setting is kept per window, the other window's C side still had the old value\
           when it was left, and the main window's value is not the one the other window was given" \
        [list $pre [expr {[lindex $main 1] ne $v1}]] [list [list 1 $v0] 1]

    ## X5: the refusal says what to type. dbg() writes through errfp, which `xschem log <file>` points
    ## at a file and `xschem log` puts back.
    reset_all; tabbed 0
    set k [second]; set top [winfo toplevel $k]
    xschem new_schematic switch .drw; update
    proc said {path} {
        set lf [file join $::SC refusal.log]
        file delete -force $lf
        xschem log $lf
        set r [xschem new_schematic destroy $path {}]
        xschem log
        set t {}
        if {[file exists $lf]} { set fd [open $lf r]; set t [string trim [read $fd]]; close $fd }
        list $r $t
    }
    set ::MB {}
    lassign [said .x9.drw] r t
    set listed 0
    foreach w [xschem windows] { if {[lindex $w 0] eq $k} { set listed 1 } }
    check "X5a the refusal of a path that names no window names the path and says what to type, and what it\
           says to type answers the window that is open (answer/names the path/says `xschem windows`/that\
           command lists the open window/prompts/window) -- it said: $t" \
        [list $r [expr {[string first {".x9.drw"} $t] >= 0}] [regexp {type: +xschem windows( |$)} $t] $listed \
              [asked] [winfo exists $top]] \
        [list 1 1 1 1 0 1]
    lassign [said .drw] r t
    check "X5b the refusal of the main window's path says it is the main window and what closes it\
           (answer/says main window/says `xschem new_schematic switch .drw ; xschem exit closewindow`/\
           prompts/window/main) -- it said: $t" \
        [list $r [regexp {main window} $t] \
              [expr {[string first {xschem new_schematic switch .drw ; xschem exit closewindow} $t] >= 0}] \
              [asked] [winfo exists $top] [mainst]] \
        [list 1 1 1 0 1 {.drw tb_bandgap.sch 0 1}]

    ## X7: with tabs, `xschem new_schematic destroy .drw` names the main window's first tab, which
    ## this command does not close. It used to ask first and find no tab to close after OK: the
    ## sheet stayed with its edit, and since OK removes the ~ its backup was gone. Now the tab is
    ## looked up before anything is asked (found by the review of the port to the private tree).
    reset_all; tabbed 1
    tab2 $LV
    xschem new_schematic switch .drw; update
    edit
    set pre [list [xschem get modified] [file exists $TBB] [xschem get current_win_path] [xschem new_schematic ntabs]]
    set ::MB {}; set ::ANS ok
    lassign [said .drw] r t
    check "X7 tabbed interface on, the main window's first tab modified and current, closed by path: nothing is           asked, the sheet keeps its edit and its ~, and the refusal says what to type (prompts/modified/the           ~ is there/says first tab/says `xschem exit closewindow`) -- it said: $t" \
        [list [lindex [asked] 0] [xschem get modified] [file exists $TBB] [regexp {first tab} $t] \
              [expr {[string first {xschem exit closewindow} $t] >= 0}]] \
        [list 0 1 1 1 1]
    check "X7.f the fixture: the sheet modified and its ~ written before the command, the first tab current,\
           one more tab open" $pre {1 1 .drw 1}
    reset_all; tabbed 0
}

# ================================================================================================
# N -- the close button pressed again while its prompt is up
# ================================================================================================
band N {
    ## A window manager's delete request is not a pointer or key event, so the dialog's grab does not
    ## hold it back: a second press runs the same close script while the first prompt waits. The
    ## stand-in does that from inside the first prompt. Every prompt gets the same answer, as Tk's
    ## dialogs do (they share one answer variable).
    foreach {row who ans} {N1 other ok N1 other cancel N2 own ok N2 own cancel} {
        reset_all; tabbed 0
        set k [second]; set top [winfo toplevel $k]
        edit
        if {$who eq "other"} { xschem new_schematic switch .drw; update }
        set cur [xschem get current_win_path]
        set ::nk $k; set ::nest 0; set ::again {}
        set ::MBHOOK { if {[incr ::nest] == 1} { lappend ::again [press_close $::nk] } }
        set ::MB {}; set ::ANS $ans
        set err [press_close $k]
        set ::MBHOOK {}
        set got [list $err $::again [asked] [winfo exists $top] [mainst]]
        if {$ans eq "ok"} {
            set want [list {} [list {}] [list 1 [list bandgap.sch $top $k]] 0 {.drw tb_bandgap.sch 0 0}]
        } elseif {$who eq "other"} {
            set want [list {} [list {}] [list 1 [list bandgap.sch $top $k]] 1 {.drw tb_bandgap.sch 0 1}]
        } else {
            set want [list {} [list {}] [list 1 [list bandgap.sch $top $k]] 1 [list $k bandgap.sch 1 1]]
        }
        check "$row.$ans [expr {$who eq "other" ? "ANOTHER window's" : "a window's OWN"}] close button pressed AGAIN\
               while its prompt is up, answered $ans: the second press asks nothing and closes nothing, there\
               is ONE prompt, and the window [expr {$ans eq "ok" ? "goes" : "stays"}] by its answer (err/what the\
               second press answered/prompts/window/current,sheet,modified,others; current before: $cur)" \
            $got $want
    }
    ## N3: ANOTHER door closes the window while its prompt is up. No pointer or key reaches one through
    ## the dialog's grab, but a script can: `xschem new_schematic destroy_all force`, run here from
    ## inside the prompt, closes the window and frees its context. The close that was waiting must
    ## find the window gone and stop: it does not look for the window again (the two sentences
    ## destroy_window() prints about a window it cannot find stay unsaid) and the main window is the
    ## current context, taking input.
    foreach ans {ok cancel} {
        reset_all; tabbed 0
        set k [second]; set top [winfo toplevel $k]
        edit
        xschem new_schematic switch .drw; update
        set lf [file join $::SC nested_all.log]
        file delete -force $lf
        set ::nest 0; set ::again {}
        set ::MBHOOK { if {[incr ::nest] == 1} { lappend ::again [catch {xschem new_schematic destroy_all force}] } }
        set ::MB {}; set ::ANS $ans
        xschem log $lf
        set err [press_close $k]
        xschem log
        set ::MBHOOK {}
        set t {}
        if {[file exists $lf]} { set fd [open $lf r]; set t [string trim [read $fd]]; close $fd }
        check "N3.$ans ANOTHER door (destroy_all force, from a script) closes the window while its prompt is up,\
               answered $ans: the close that was waiting stops there (err/the other door's catch/prompts/window/\
               it went looking for the window again/current,sheet,modified,others/semaphore) -- it said: $t" \
            [list $err $::again [lindex [asked] 0] [winfo exists $top] \
                  [regexp {has been destroyed|no window to destroy} $t] [mainst] [xschem get semaphore]] \
            [list {} 0 1 0 0 {.drw tb_bandgap.sch 0 0} 0]
    }
    ## N4: the same, answered OK, with an unsaved edit in the MAIN window. The question that was
    ## waiting comes back with OK for a window that is gone, and the context left current is the main
    ## window: OK must not drop the main window's ~ (ask_drop_unsaved(), save.c, removes files only
    ## while the context it asked about is still the current one).
    reset_all; tabbed 0
    edit
    set k [second]; set top [winfo toplevel $k]
    edit
    xschem new_schematic switch .drw; update
    set pre [list [file exists $BGB] [file exists $TBB]]
    set ::nest 0; set ::again {}
    set ::MBHOOK { if {[incr ::nest] == 1} { lappend ::again [catch {xschem new_schematic destroy_all force}] } }
    set ::MB {}; set ::ANS ok
    set err [press_close $k]
    set ::MBHOOK {}
    check "N4 the main window modified too, another door closes the second window while its question is up,           answered OK: the main window keeps its edit AND its ~ (err/window/current,sheet,modified,others/the           main window's ~ is still there; the two ~ files before: $pre)" \
        [list $err [winfo exists $top] [mainst] [file exists $TBB]] \
        [list {} 0 {.drw tb_bandgap.sch 1 0} 1]

    ## N5: the same for what Quit runs for the other windows. While its question for one window is
    ## up, ANOTHER window's close button is pressed and would be answered OK. The sweep still holds
    ## that window's context (it is next in line, or the one it goes back to): the press closes
    ## nothing and asks nothing, and the sweep goes on to ask about that window itself. Before the
    ## guard the nested close freed the context under the sweep and xschem died.
    reset_all; tabbed 0
    set k1 [second]; set top1 [winfo toplevel $k1]; edit
    xschem new_schematic create_window {} $LV; update
    set k2 [xschem get current_win_path]; set top2 [winfo toplevel $k2]; edit
    xschem new_schematic switch .drw; update
    set ::N5K $k2; set ::nest 0
    set ::MBHOOK { if {[incr ::nest] == 1} { set ::ANS ok; press_close $::N5K; set ::ANS cancel } }
    set ::MB {}; set ::ANS cancel
    set e [catch {xschem new_schematic destroy_all {}} err]; update
    set ::MBHOOK {}
    check "N5 Quit's sweep asking about one window, another window's close button pressed meanwhile (it would\
           be answered OK): nothing is closed from inside the question, each window is asked about once by\
           the sweep, and with Cancel both stay (err/questions/the two windows/current)" \
        [list $e [asked_names] [winfo exists $top1] [winfo exists $top2] [xschem get current_win_path]] \
        [list 0 [list [list bandgap.sch $top1 $k1] [list lvnand.sch $top2 $k2]] 1 1 .drw]

    ## N6: THE WINDOW THIS CALL GOES BACK TO is closed while the question is up. Three contexts: the
    ## main window, a second window with an edit, and a third window that is the CURRENT context
    ## when the second window's close button is pressed. With the question up the third window's own
    ## close button is pressed; it has no edit and closes. The call that was waiting used to make
    ## that freed context current on either answer, and xschem died. The window the question was
    ## about takes its place: after Cancel it is the current context, after OK the close goes where
    ## a close of the current window goes: the tab last visited (the legs "front", with a second tab
    ## in front in the main window), else the main window. Found by the review of the port to the
    ## private tree, whose own older repair of the close button looked the context up again after
    ## the question; the legs "front" by the review of this repair, whose first cut went to the
    ## main window's first tab.
    foreach {tb tname} {0 off 1 on 1 front} {
        foreach {ans left} {ok 0 cancel 1} {
            reset_all; tabbed $tb
            set back .drw
            if {$tname eq "front"} { set back [tab2 $LV] }
            set k1 [second]; set top1 [winfo toplevel $k1]; edit
            xschem new_schematic create_window {} $LV; update
            set k2 [xschem get current_win_path]; set top2 [winfo toplevel $k2]
            set ::N6K $k2; set ::nest 0; set ::again {}
            set ::MBHOOK { if {[incr ::nest] == 1} { lappend ::again [press_close $::N6K] } }
            set ::MB {}; set ::ANS $ans
            set pre [xschem get current_win_path]
            set err [press_close $k1]
            set ::MBHOOK {}
            check "N6.$tname.$ans tabbed interface [expr {$tb ? "on" : "off"}][expr {$tname eq "front" ? ", a second tab in front" : ""}],\
                   a third window current, the second window's close button pressed, the third window closed\
                   by its own button while the question is up, answered $ans: xschem lives, ONE prompt, the\
                   second window [expr {$left ? "stays and is the current context" : "goes and the main window's sheet in front is the current context"}],\
                   the third is gone, and the tab in front is the one that was (err/the nested close/prompts/\
                   second/third/current/tab in front/semaphore; current before:\
                   [expr {$pre eq $k2 ? {the third window} : $pre}])" \
                [list $err $::again [lindex [asked] 0] [winfo exists $top1] [winfo exists $top2] \
                      [xschem get current_win_path] [frontwin] [xschem get semaphore]] \
                [list {} {{}} 1 $left 0 [expr {$left ? $k1 : $back}] $back 0]
        }
    }
    reset_all; tabbed 0
}

# ================================================================================================
# M -- a menu of a separate window acts on that window
# ================================================================================================
band M {
    foreach {tb tname} {0 off 1 on} {
        foreach {row ans} {M1 cancel M2 ok} {
            reset_all; tabbed $tb
            set k [second]; set top [winfo toplevel $k]
            edit
            xschem new_schematic switch .drw; update
            set pre [mainst]
            set ::MB {}; set ::ANS $ans
            ## the File menu is posted, as a click on "File" posts it, and the entry invoked
            set m $top.menubar.file
            $m post [expr {[winfo rootx $top] + 5}] [expr {[winfo rooty $top] + 5}]; update
            set posted [xschem get current_win_path]
            set e [catch {$m invoke {Close schematic}} err]; update
            catch {$m unpost}; update
            set got [list $posted $e [asked] [winfo exists $top] [mainst]]
            xschem new_schematic switch .drw; update
            lappend got [file tail [xschem get schname]] [xschem get modified]
            if {$ans eq "cancel"} {
                set want [list $k 0 [list 1 [list bandgap.sch $top $k]] 1 [list $k bandgap.sch 1 1] tb_bandgap.sch 0]
            } else {
                set want [list $k 0 [list 1 [list bandgap.sch $top $k]] 0 {.drw tb_bandgap.sch 0 0} tb_bandgap.sch 0]
            }
            check "$row.$tname tabbed interface $tname, File > Close schematic picked in ANOTHER window's own menu, the\
                   main window current and clean, that window modified, answered $ans: posting its menu makes it\
                   current, ONE prompt naming its cell on it, it [expr {$ans eq "ok" ? "goes" : "stays"}], and the main\
                   window keeps its sheet (context once posted/err/prompts/window/current,sheet,modified,others/\
                   the main window's sheet, modified; before: $pre)" $got $want
        }
        ## M3: a menu that had a -postcommand of its own
        reset_all; tabbed $tb
        set k [second]; set top [winfo toplevel $k]
        xschem new_schematic switch .drw; update
        set m $top.menubar.edit
        set own [lindex [split [string trim [$m cget -postcommand]] \n] end]
        $m post [expr {[winfo rootx $top] + 5}] [expr {[winfo rooty $top] + 5}]; update
        set posted [xschem get current_win_path]
        catch {$m unpost}; update
        check "M3.$tname tabbed interface $tname, the Edit menu of another window, which has a -postcommand of its\
               own: posting it makes that window current, and its own command is still the last thing run\
               (context once posted/the last line of its -postcommand)" \
            [list $posted $own] [list $k "edit_menu_post $top"]
    }
}

# ================================================================================================
# B -- OK at the question drops the ~ files that hold the edit (rows T2 and T6 are the same ruling
#      for a separate window's close button)
# ================================================================================================
band B {
    ## B1: a tab's close
    foreach {ans want} {cancel {1 {{bandgap.sch . KEY}} 1 b} ok {1 {{bandgap.sch . KEY}} 0 {}}} {
        reset_all; tabbed 1
        set t [tab2 $BG]; edit
        set pre [list [xschem get modified] [baks]]
        set ::MB {}; set ::ANS $ans
        xschem new_schematic destroy $t {}; update
        check "B1.$ans a tab with an unsaved edit, closed, answered $ans: one question naming its cell; the tab\
               [expr {$ans eq "ok" ? "goes and its ~ goes with it" : "stays and so does its ~"}]\
               (count/question/tabs left/~ files; before: $pre)" \
            [list [llength $::MB] [asked_names] [xschem new_schematic ntabs] [baks]] [string map [list KEY $t] $want]
    }
    ## B2: the main window's sheet closed while another window is open (`xschem exit`). With the
    ## tabs off the other window's sheet moves in; with them on (issue 2422) that window stays as
    ## it is and the main window is cleared, and xschem does not end
    foreach {tb tname} {0 off 1 on} {
        foreach {ans want} {cancel {1 {{tb_bandgap.sch . .drw}} tb_bandgap.sch 1 t} ok {1 {{tb_bandgap.sch . .drw}} bandgap.sch 0 {}}} {
            reset_all; tabbed $tb
            edit
            set k [second]
            xschem new_schematic switch .drw; update
            set pre [list [mainst] [baks]]
            set ::MB {}; set ::ANS $ans
            xschem exit closewindow; update
            xschem new_schematic switch .drw; update
            if {$tb && $ans eq "ok"} { set want {1 {{tb_bandgap.sch . .drw}} untitled.sch 1 {}} }
            check "B2.$tname.$ans tabbed interface $tname, the main window's sheet edited and closed while another\
                   window is open, answered $ans: one question naming it;\
                   [expr {$ans eq "ok" ? ($tb ? "its ~ goes, the main window is cleared, the other window stays" : "its ~ goes, the other window's sheet moves in") : "it stays and so does its ~"}]\
                   (count/question/the main window's sheet/other windows/~ files; before: $pre)" \
                [list [llength $::MB] [asked_names] [file tail [xschem get schname]] [xschem new_schematic ntabs] \
                    [baks]] $want
        }
    }
    ## B3: what Quit runs for the other windows (tabbed interface off) and tabs (on)
    foreach {tb tname} {0 off 1 on} {
        reset_all; tabbed $tb
        if {$tb} { set k [tab2 $BG] } else { set k [second] }
        edit
        xschem new_schematic switch .drw; update
        set pre [list [mainst] [baks]]
        set ::MB {}; set ::ANS ok
        xschem new_schematic destroy_all {}; update
        check "B3.$tname tabbed interface $tname, the other [expr {$tb ? "tab" : "window"}] edited, then what Quit\
               runs for the others, answered OK: one question, it goes and its ~ goes with it\
               (count/others left/~ files; before: $pre)" \
            [list [llength $::MB] [xschem new_schematic ntabs] [baks]] {1 0 {}}
    }
    ## B4: a ~ this session did not write is not this session's to remove
    reset_all; tabbed 0
    set k [second]; set top [winfo toplevel $k]
    set ::autosave_backup 0
    edit
    set pre [list [xschem get modified] [baks]]
    file copy -force [file join $SRCL bandgap schematic bandgap.sch] $BGB
    set seeded [md5f $BGB]
    xschem new_schematic switch .drw; update
    set ::MB {}; set ::ANS ok
    press_close $k
    set ::autosave_backup 1
    check "B4 an edit made with the autosave off (no ~ written), a ~ put beside the cell by someone else, the\
           window closed with OK: the window goes and that ~ is untouched\
           (count/window/~ unchanged; before the ~ was put there: $pre)" \
        [list [llength $::MB] [winfo exists $top] [expr {[md5f $BGB] eq $seeded}]] {1 0 1}

    ## B5: a ~ another open window still relies on. The main window's sheet is edited, an instance
    ## of it is opened in a new tab or window (the product's own open_sub_schematic: the new one
    ## carries the mark of the edited level above it), and the new one is closed with OK. The main
    ## window must keep its edit through its next descend and return, and its ~.
    foreach {tb tname} {1 tab 0 window} {
        reset_all; tabbed $tb
        edit
        set w0 [xschem get wires]
        xschem unselect_all; xschem select instance x1 fast
        set e [catch {open_sub_schematic} err]; update
        set k [xschem get current_win_path]
        set pre [list $e $k [file tail [xschem get schname]] [baks]]
        set ::MB {}; set ::ANS ok
        xschem new_schematic destroy $k {}; update
        xschem new_schematic switch .drw; update
        set got [list [llength $::MB] [xschem new_schematic ntabs] [xschem get modified] [baks]]
        xschem unselect_all; xschem select instance x1 fast
        set d [xschem descend]; update
        xschem go_back 1; update
        lappend got $d [file tail [xschem get schname]] [xschem get modified] [expr {[xschem get wires] == $w0}] [baks]
        check "B5.$tname the main window's sheet edited, an instance of it opened in a new $tname, that $tname closed\
               with OK: the main window still has its edit and its ~, and keeps both through a descend and\
               return (questions/others left/modified/~ files, then descend/sheet/modified/wires as\
               before/~ files; the new $tname: $pre)" \
            $got [list 1 0 1 t 1 tb_bandgap.sch 1 1 t]
    }

    ## B5.deep: the same from one level down, where the claim is the MARK of a level above and not
    ## the file written last. The main window's sheet is edited, then the sheet one level down too
    ## (so the file written last is the lower one's); an instance there is opened in a new window,
    ## which carries the marks of both levels above it, and is closed with OK. Back up in the main
    ## window (the lower sheet's edit dropped at its own question) the top sheet still has its edit.
    reset_all; tabbed 0
    edit
    set w0 [xschem get wires]
    xschem unselect_all; xschem select instance x1 fast
    set d [xschem descend]; update
    xschem set readonly 0; edit
    xschem unselect_all; xschem select instance x1 fast
    set e [catch {open_sub_schematic} err]; update
    set k [xschem get current_win_path]
    set pre [list $d $e $k [file tail [xschem get schname]] [baks]]
    set top [winfo toplevel $k]
    set ::MB {}; set ::ANS ok
    xschem new_schematic destroy $k {}; update
    xschem new_schematic switch .drw; update
    set got [list [asked_names] [baks]]
    set ::AS {}; set ::ASANS no
    xschem go_back 1; update
    lappend got [xschem get currsch] [file tail [xschem get schname]] [xschem get modified] \
        [expr {[xschem get wires] == $w0}]
    check "B5.deep the main window's sheet and the sheet one level down both edited, an instance there opened\
           in a new window, that window closed with OK: both ~ files stay (the main window relies on them),\
           and back up the top sheet still has its edit (question/~ files, then level/sheet/modified/wires\
           as before; descend, open, the new window, its sheet, ~ files before: $pre)" \
        $got [list [list [list {bandgap.sch, tb_bandgap.sch} $top $k]] {b t} 0 tb_bandgap.sch 1 1]

    ## B5.same: two windows on ONE cell, both edited. The first closed with OK leaves the ~ (the
    ## second still relies on it); the second closed with OK removes it.
    reset_all; tabbed 0
    set k1 [second]; set top1 [winfo toplevel $k1]; edit
    set ::ANS ok
    set k2 [win2 $BG]; set top2 [winfo toplevel $k2]; edit
    set pre [list [expr {$k1 ne $k2}] [file tail [xschem get schname]] [baks]]
    xschem new_schematic switch .drw; update
    set ::MB {}; set ::ANS ok
    press_close $k1
    set got [list [winfo exists $top1] [baks]]
    press_close $k2
    lappend got [winfo exists $top2] [baks] [llength $::MB]
    check "B5.same two windows on one cell, both edited, closed one after the other with OK: the ~ stays after\
           the first (the second relies on it) and goes with the second (first window/~ files, second\
           window/~ files/questions; two windows, the cell, ~ files before: $pre)" $got [list 0 b 0 {} 2]

    ## B8: the same loss through another door. Ctrl-W (close_schematic_window) in a tab or window
    ## opened on an instance of an edited sheet used to walk up to that sheet and ask Save / No /
    ## Cancel; No dropped this window's copy. Since issue 2077 it asks nothing there (the main
    ## window still holds the sheet with its edits) and closes. The sheet is still open, edited,
    ## in the main window: its ~ stays, and the main window keeps the edit through a descend and
    ## return.
    foreach {tb tname} {1 tab 0 window} {
        reset_all; tabbed $tb
        edit
        set w0 [xschem get wires]
        xschem unselect_all; xschem select instance x1 fast
        set e [catch {open_sub_schematic} err]; update
        set k [xschem get current_win_path]
        set ::AS {}; set ::ASANS no; set ::MB {}; set ::ANS ok
        close_schematic_window; update
        xschem new_schematic switch .drw; update
        set got [list [llength $::AS] [xschem new_schematic ntabs] [xschem get modified] [baks]]
        xschem unselect_all; xschem select instance x1 fast
        set d [xschem descend]; update
        xschem go_back 1; update
        lappend got [xschem get modified] [expr {[xschem get wires] == $w0}] [baks]
        check "B8.$tname the main window's sheet edited, an instance of it opened in a new $tname, Ctrl-W there\
               closes it with no question (issue 2077): the main window still has its edit and its ~,\
               through a descend and return\
               (Save questions/others left/modified/~ files, then modified/wires as before/~ files;\
               open: $e, the new $tname: $k)" $got [list 0 0 1 t 1 1 t]
    }

    ## B6: the level above is CLEAN and a ~ someone else left lies beside it; only the level on
    ## screen is edited. The question names the level on screen alone and OK leaves that ~ alone.
    reset_all; tabbed 0
    set k [second]; set top [winfo toplevel $k]
    file copy -force [file join $SRCL bandgap schematic bandgap.sch] $BGB
    set seeded [md5f $BGB]
    xschem unselect_all; xschem select instance x1 fast
    set d [xschem descend]; update
    xschem set readonly 0; edit
    set pre [list $d [xschem get currsch] [xschem get modified] [baks]]
    xschem new_schematic switch .drw; update
    set ::MB {}; set ::ANS ok
    press_close $k
    check "B6 a window one level down, the level on screen edited, the level above clean with a ~ beside it\
           that this session did not write, closed with OK: the question names the level on screen only,\
           its own ~ goes and the other is untouched (question/window/~ files/that ~ unchanged; fixture\
           descend,level,modified,~: $pre)" \
        [list [asked_names] [winfo exists $top] [baks] [expr {[md5f $BGB] eq $seeded}]] \
        [list [list [list bandgap_opamp.sch $top $k]] 0 b 1]

    ## B7: the autosave switched off before the close. The level above has this session's edit in
    ## its ~. Until issue 1959 the question did not count that level with the autosave off (and
    ## with only the level above edited the close asked nothing at all); it now names it whatever
    ## the setting says, as with the autosave on, and OK drops what it named.
    reset_all; tabbed 0
    set k [second]; set top [winfo toplevel $k]
    edit
    xschem unselect_all; xschem select instance x1 fast
    set d [xschem descend]; update
    set ::autosave_backup 0
    xschem set readonly 0; edit
    set pre [list $d [xschem get currsch] [xschem get modified] [baks]]
    xschem new_schematic switch .drw; update
    set ::MB {}; set ::ANS ok
    press_close $k
    set ::autosave_backup 1
    check "B7 a window one level down, the level above edited (its ~ written), then the autosave switched off\
           and the level on screen edited, closed with OK: the question names both levels, as it does with\
           the autosave on (issue 1959), and the ~ of the level above, which it named, goes\
           (question/window/~ files; fixture descend,level,modified,~: $pre)" \
        [list [asked_names] [winfo exists $top] [baks]] \
        [list [list [list {bandgap_opamp.sch, bandgap.sch} $top $k]] 0 {}]
}

# ================================================================================================
# H -- the question names the cells that hold the edits
# ================================================================================================
band H {
    foreach {row both} {H1 0 H2 1} {
        foreach ans {cancel ok} {
            reset_all; tabbed 0
            set k [second]; set top [winfo toplevel $k]
            edit
            xschem unselect_all; xschem select instance x1 fast
            set d [xschem descend]; update
            ## the Cadence-style profile opens a level it descends into read-only (Edit > Make Editable)
            if {$both} { xschem set readonly 0; edit }
            set pre [list $d [xschem get currsch] [file tail [xschem get schname]] [xschem get modified] [baks]]
            xschem new_schematic switch .drw; update
            set ::MB {}; set ::ANS $ans
            press_close $k
            set names [expr {$both ? "bandgap_opamp.sch, bandgap.sch" : "bandgap.sch"}]
            set left  [expr {$ans eq "ok" ? {} : ($both ? {b o} : {b})}]
            check "$row.$ans a second window on bandgap.sch, edited, then descended into x1\
                   [expr {$both ? "and edited there too" : "(clean)"}], closed from the main window, answered $ans:\
                   one question naming [expr {$both ? "both cells, the one on screen first" : "the PARENT, which holds the edit"}];\
                   [expr {$ans eq "ok" ? "the window and the ~ files go" : "the window and the ~ files stay"}]\
                   (question/window/~ files; fixture descend,level,sheet,modified,~: $pre)" \
                [list [asked_names] [winfo exists $top] [baks]] \
                [list [list [list $names $top $k]] [expr {$ans ne "ok"}] $left]
            check "$row.$ans.f the fixture: one level down in bandgap_opamp.sch, the parent's edit in its ~" \
                $pre [list 1 1 bandgap_opamp.sch $both [expr {$both ? {b o} : {b}}]]
        }
    }
}

# ================================================================================================
# Q -- Quit asks about each sheet once, and a Cancel anywhere keeps what was not yet agreed
# ================================================================================================
band Q {
    ## ISSUE 1978: QUIT ASKS EVERY QUESTION FIRST AND CLOSES AFTERWARDS. Every sheet with unsaved
    ## edits is asked about with Quit's own question (`Ask Save`: Yes, Cancel, No), the window Quit
    ## was pressed in first; the engine's box with OK and Cancel is no longer part of Quit. A No is
    ## only noted: nothing is closed and no ~ is removed until every question is answered.
    ## Q1: Quit pressed in a separate window; three modified sheets. No at the question for that
    ## window, Cancel at the next sheet's question: the quit stops there. Every window stays, with
    ## its edit and its ~ (the ~ of the window answered No was never removed).
    reset_all; tabbed 0
    edit
    set k1 [second]; set top1 [winfo toplevel $k1]; edit
    set k2 [win2 $LV]; set top2 [winfo toplevel $k2]; edit
    xschem new_schematic switch $k1; update
    set w1 [xschem get wires]
    set pre [list [xschem get current_win_path] [xschem get modified] [baks]]
    set ::MB {}; set ::ANS cancel; set ::AS {}; set ::ASANS {}; set ::ASLIST {no cancel}
    quit_xschem; update
    set ::ASLIST {}
    check "Q1 Quit pressed in a separate window, three modified sheets, No for that window, Cancel at the next\
           question: its sheet is asked about ONCE, first, the next sheet once, the quit stops: all three\
           windows stay, the window Quit was pressed in is current and still has its edit and its ~\
           (how many of Quit's questions, the first/the engine's box, never/the three windows/current,\
           modified,wires as before/~ files; before: $pre)" \
        [list [llength $::AS] [lindex $::AS 0] [asked_names] [list [winfo exists $top1] [winfo exists $top2] [winfo exists .drw]] \
            [list [xschem get current_win_path] [xschem get modified] [expr {[xschem get wires] == $w1}]] [baks]] \
        [list 2 [list bandgap.sch $k1] {} {1 1 1} [list $k1 1 1] {b t l}]

    ## Q1b: the same, every sheet answered No: each sheet asked about once, then xschem exits (the
    ## exit is counted, not obeyed) and no ~ is left.
    reset_all; tabbed 0
    edit
    set k1 [second]; set top1 [winfo toplevel $k1]; edit
    set k2 [win2 $LV]; set top2 [winfo toplevel $k2]; edit
    xschem new_schematic switch $k1; update
    set ::MB {}; set ::ANS ok; set ::AS {}; set ::ASANS no; set ::EXITED 0
    fake_exit 1
    set e [catch {quit_xschem} err]; update
    fake_exit 0
    check "Q1b the same, No at every question: the window Quit was pressed in first, one question for each\
           other sheet, never the engine's box, and xschem exits\
           (err/the first question/the sheets asked about/the engine's box/exits/~ files left)" \
        [list $e [lindex $::AS 0] [lsort $::AS] [asked_names] $::EXITED [baks]] \
        [list 0 [list bandgap.sch $k1] [lsort [list [list bandgap.sch $k1] [list lvnand.sch $k2] {tb_bandgap.sch .drw}]] {} 1 {}]

    ## Q2: Quit pressed in the main window, another window modified and kept
    reset_all; tabbed 0
    edit
    set w0 [xschem get wires]
    set k1 [second]; set top1 [winfo toplevel $k1]; edit
    xschem new_schematic switch .drw; update
    set ::MB {}; set ::ANS cancel; set ::AS {}; set ::ASANS {}; set ::ASLIST {no cancel}
    quit_xschem; update
    set ::ASLIST {}
    check "Q2 Quit pressed in the main window, its sheet and another window's modified, No for the main\
           window's sheet and Cancel for the other: each asked about once, the quit stops, and BOTH sheets\
           stay as they were, the main window's with its edit and its ~\
           (Quit's question/the other questions/the other window/current, sheet, modified, wires as\
           before/~ files)" \
        [list $::AS [asked_names] [winfo exists $top1] \
            [list [xschem get current_win_path] [file tail [xschem get schname]] [xschem get modified] \
                  [expr {[xschem get wires] == $w0}]] [baks]] \
        [list [list {tb_bandgap.sch .drw} [list bandgap.sch $k1]] {} 1 {.drw tb_bandgap.sch 1 1} {b t}]

    ## Q3: Quit pressed on a tab; the first tab says Cancel
    reset_all; tabbed 1
    edit
    set t [tab2 $BG]; edit
    set ::MB {}; set ::ANS cancel; set ::AS {}; set ::ASANS {}; set ::ASLIST {no cancel}
    quit_xschem; update
    set ::ASLIST {}
    check "Q3 tabbed interface on, Quit pressed on a modified tab with the first tab modified too, No for the\
           tab and Cancel for the first tab: each asked about once, the quit stops, the tab stays, current,\
           with its edit and its ~ (Quit's question/the other questions/tabs left/current/sheet/modified/~)" \
        [list $::AS [asked_names] [xschem new_schematic ntabs] [xschem get current_win_path] \
            [file tail [xschem get schname]] [xschem get modified] [baks]] \
        [list [list [list bandgap.sch $t] {tb_bandgap.sch .drw}] {} 1 $t bandgap.sch 1 {b t}]

    ## Q4: Yes at Quit's question and a save that does not happen (the file cannot be written). The
    ## answer was not "drop it": the quit stops, nothing else is asked, the sheet keeps its edit.
    foreach {tb tname} {0 off 1 on} {
        reset_all; tabbed $tb
        edit
        set w0 [xschem get wires]
        if {$tb} { set k [tab2 $BG] } else { set k [second] }
        xschem new_schematic switch .drw; update
        file attributes $TB -permissions 0444
        rename ::alert_ ::cow_real_alert; set ::ALERTS {}
        proc ::alert_ {args} { lappend ::ALERTS [lindex $args 0] }
        set ::MB {}; set ::ANS ok; set ::AS {}; set ::ASANS yes; set ::EXITED 0
        fake_exit 1
        set e [catch {quit_xschem} err]; update
        fake_exit 0
        rename ::alert_ {}; rename ::cow_real_alert ::alert_
        file attributes $TB -permissions 0644
        check "Q4.$tname tabbed interface $tname, Quit in the main window, Yes at its question, the file not\
               writable: the quit stops, nothing else is asked, xschem does not exit, the sheet keeps its edit\
               and still reads modified, the other one is still open (err/the file says nothing was written/\
               other questions/exits/modified/wires as before/others; the save said: $::ALERTS)" \
            [list $e [md5f $TB] [llength $::MB] $::EXITED [xschem get modified] \
                  [expr {[xschem get wires] == $w0}] [xschem new_schematic ntabs]] \
            [list 0 $TB_MD5 0 0 1 1 1]
    }

    ## Q5: ANOTHER WINDOW BECOMES MODIFIED WHILE THE ASE-L QUESTION IS UP (it runs an event loop,
    ## and its form `Save State` holds no grab). That window was clean when the sheets were asked
    ## about, so it has no answer: Quit looks again after its last question and asks about it; it
    ## used to be closed with no question (issue 1978, the second pass: the row's old claim, on
    ## the road Quit takes today). Cancel there keeps every window. The ASE-L question is stood
    ## in for: it edits the other window and becomes current there, and it is asked once.
    reset_all; tabbed 0
    edit
    set k1 [second]; set top1 [winfo toplevel $k1]
    xschem new_schematic switch .drw; update
    set hadq {}
    foreach q {close_ask_sessions close_ask_pending} {
        if {[info commands ::ase::ui::$q] ne {}} { rename ::ase::ui::$q ::ase::ui::cow_real_$q; lappend hadq $q }
    }
    namespace eval ::ase::ui {}
    set ::q5_asked 0
    proc ::ase::ui::close_ask_pending {{skip {}}} { return [expr {$::q5_asked ? {} : {q5}}] }
    proc ::ase::ui::close_ask_sessions {{skip {}}} \
        "incr ::q5_asked; xschem new_schematic switch $k1; update; edit; return 1"
    set pre [list [xschem get unsaved_elsewhere] [xschem get modified]]
    set ::MB {}; set ::ANS cancel; set ::AS {}; set ::ASANS {}; set ::ASLIST {no cancel}; set ::EXITED 0
    fake_exit 1
    set e [catch {quit_xschem} err]; update
    fake_exit 0
    set ::ASLIST {}
    foreach q {close_ask_sessions close_ask_pending} { rename ::ase::ui::$q {} }
    foreach q $hadq { rename ::ase::ui::cow_real_$q ::ase::ui::$q }
    check "Q5 Quit in the main window, No at its question, then another window, clean until then, becomes\
           modified while the ASE-L question is up, Cancel at that window's question: that window is asked\
           about (it used to be closed with no question), xschem does not exit, and both windows stay with\
           their edits (err/Quit's questions/the engine's box/the ASE-L question asked/exits/the other\
           window/its sheet modified/the main window's sheet; before: nothing unsaved elsewhere, the main\
           sheet modified: $pre)" \
        [list $e $::AS [asked_names] $::q5_asked $::EXITED [winfo exists $top1] \
              [llength [xschem get unsaved_elsewhere]] [mainst_of_main]] \
        [list 0 [list {tb_bandgap.sch .drw} [list bandgap.sch $k1]] {} 1 0 1 1 {tb_bandgap.sch 1}]

    ## Q6: Quit pressed in a separate window whose context is busy. The switch to the main window,
    ## to ask about its sheet, is refused: no answer is taken for the main window's sheet, the quit
    ## stops, nothing is dropped.
    reset_all; tabbed 0
    edit
    set k1 [second]; set top1 [winfo toplevel $k1]; edit
    xschem set semaphore 1
    set ::MB {}; set ::ANS ok; set ::AS {}; set ::ASANS no; set ::EXITED 0
    fake_exit 1
    set e [catch {quit_xschem} err]; update
    fake_exit 0
    xschem set semaphore 0
    check "Q6 Quit pressed in a separate window whose context is busy, No at its question, the main window's\
           sheet modified too: the main window cannot be made current to be asked about, so the quit stops:\
           xschem does not exit and both sheets keep their edits (err/exits/the separate window/its\
           modified flag/the main window's sheet, modified)" \
        [list $e $::EXITED [winfo exists $top1] [xschem get modified] [mainst_of_main]] \
        [list 0 0 1 1 {tb_bandgap.sch 1}]
}

# ================================================================================================
# C -- the main window's close button while a separate window is current (tabbed interface on)
# ================================================================================================
band C {
    ## Issue 2050: with the tabbed interface on, a close of the main window that does not end xschem
    ## asks as Ctrl-w does, with `Ask Save` (the stand-in above records {cell context}); the engine's
    ## box is no longer asked there. What these rows hold is unchanged: the question is about the
    ## MAIN window's sheet, with the main window's context current.
    foreach {row ans} {C1 cancel C2 no} {
        reset_all; tabbed 1
        edit
        set k [second]; set top [winfo toplevel $k]; edit
        set pre [list [xschem get current_win_path] [baks]]
        set ::MB {}; set ::ANS cancel
        set ::AS {}; set ::ASLIST {}; set ::ASOVER {}; set ::ASANS [expr {$ans eq "cancel" ? {} : "no"}]
        set err [press_close .drw]
        set got [list $err [asked_names] $::AS $::ASOVER [winfo exists $top] [xschem get current_win_path]]
        set ::ASANS {}
        xschem new_schematic switch .drw; update
        lappend got [file tail [xschem get schname]] [xschem get modified] [baks]
        if {$ans eq "cancel"} {
            set want [list {} {} {{tb_bandgap.sch .drw}} . 1 $k tb_bandgap.sch 1 {b t}]
            set says "nothing is closed, and the separate window is current again"
        } else {
            ## issue 2422: the separate window is no longer taken in: it stays, with its edit
            set want [list {} {} {{tb_bandgap.sch .drw}} . 1 $k untitled.sch 0 b]
            set says "the main window's sheet and its ~ go, and the separate window stays with its edit, current again"
        }
        check "$row tabbed interface on, the main window and a separate window both modified, the SEPARATE window\
               current, the MAIN window's close button, answered $ans: one question about the main window's\
               sheet, on the main window, asked with `Ask Save`; $says\
               (err/the engine's box/question/the window it came up over/the separate window/current/the main window's sheet, modified/~ files; before: $pre)" \
            $got $want
    }
    ## C3: with tabs it is the tab in front
    foreach ans {cancel no} {
        reset_all; tabbed 1
        set t [tab2 $LV]; edit
        set k [win2 $BG]; set top [winfo toplevel $k]
        set pre [list [xschem get current_win_path] [frontwin]]
        set ::MB {}; set ::ANS cancel
        set ::AS {}; set ::ASLIST {}; set ::ASOVER {}; set ::ASANS [expr {$ans eq "cancel" ? {} : "no"}]
        set err [press_close .drw]
        set ::ASANS {}
        check "C3.$ans tabbed interface on, a modified tab in front in the main window, a clean separate window\
               current, the MAIN window's close button, answered $ans: one question about the tab in front,\
               over the main window, asked with `Ask Save` (issue 2050);\
               [expr {$ans eq "no" ? "that tab goes" : "nothing is closed"}], the separate window stays and is current\
               again (err/the engine's box/question/the window it came up over/tabs and windows left/the separate window/current; before: $pre)" \
            [list $err [asked_names] $::AS $::ASOVER [xschem new_schematic ntabs] [winfo exists $top] [xschem get current_win_path]] \
            [list {} {} [list [list lvnand.sch $t]] . [expr {$ans eq "no" ? 1 : 2}] 1 $k]
    }
}

# ================================================================================================
# P -- a menu of the main window acts on the main window
# ================================================================================================
band P {
    foreach {tb tname} {0 off 1 on} {
        foreach {row ans} {P1 cancel P2 ok} {
            reset_all; tabbed $tb
            edit
            set k [second]; set top [winfo toplevel $k]
            set pre [list [xschem get current_win_path] [xschem get modified]]
            set ::MB {}; set ::ANS $ans
            set m .menubar.file
            $m post [expr {[winfo rootx .] + 5}] [expr {[winfo rooty .] + 5}]; update
            set posted [xschem get current_win_path]
            set e [catch {$m invoke {Close schematic}} err]; update
            catch {$m unpost}; update
            set got [list $posted $e [asked_names] [winfo exists $top]]
            xschem new_schematic switch .drw; update
            lappend got [file tail [xschem get schname]] [xschem get modified]
            if {$ans eq "cancel"} {
                set want [list .drw 0 {{tb_bandgap.sch . .drw}} 1 tb_bandgap.sch 1]
            } else {
                ## issue 2422: with the tabs on the separate window stays and the main one is cleared
                set want [expr {$tb ? [list .drw 0 {{tb_bandgap.sch . .drw}} 1 untitled.sch 0]
                                    : [list .drw 0 {{tb_bandgap.sch . .drw}} 0 bandgap.sch 0]}]
            }
            check "$row.$tname tabbed interface $tname, File > Close schematic picked in the MAIN window's menu, a\
                   clean separate window current, the main window's sheet modified, answered $ans: posting the menu\
                   makes the main window current, one question about ITS sheet;\
                   [expr {$ans eq "ok" ? ($tb ? "its sheet goes and the other window stays" : "its sheet goes and the other window's moves in") : "nothing is closed"}]\
                   (context once posted/err/question/the separate window/the main window's sheet, modified;\
                   before: $pre)" $got $want
        }
    }
    ## P3: with tabs, the tab in front
    reset_all; tabbed 1
    set t [tab2 $LV]
    set k [win2 $BG]
    .menubar.file post [expr {[winfo rootx .] + 5}] [expr {[winfo rooty .] + 5}]; update
    set posted [list [xschem get current_win_path] [file tail [xschem get schname]]]
    catch {.menubar.file unpost}; update
    check "P3 tabbed interface on, a second tab in front in the main window, a separate window current: posting\
           a menu of the main window makes the tab in FRONT current (context, sheet)" $posted [list $t lvnand.sch]
    ## P4: a menu that had a -postcommand of its own keeps it, after the switch: the Edit menu,
    ## posted while a separate window is current
    reset_all; tabbed 0
    set k [second]
    set pc [split [string trim [.menubar.edit cget -postcommand]] \n]
    .menubar.edit post [expr {[winfo rootx .] + 5}] [expr {[winfo rooty .] + 5}]; update
    set posted [xschem get current_win_path]
    catch {.menubar.edit unpost}; update
    check "P4 the main window's Edit menu, which has a -postcommand of its own, posted while a separate window\
           is current: the main window becomes current, and its own command is still the last thing run\
           (context once posted/first line/whether the last line is its own)" \
        [list $posted [lindex $pc 0] [string match edit_menu_post* [lindex $pc end]]] {.drw menu_window_current 1}

    ## P5 / M4: a COPY is being placed in one window (the objects ride the pointer) and a menu of
    ## ANOTHER window is posted. The context stays with the copy. The window that holds a copy takes
    ## the pointer back only as a redraw, so a switch made by the menu left the copy stranded there
    ## and the clicks meant to place it acted on the other window's sheet (found by the review of the
    ## port to the private tree). The key door has the same limit (row Y9).
    reset_all; tabbed 0
    set k [second]; set top [winfo toplevel $k]
    xschem select_all; update
    typed $k 99
    set pre [list [xschem get current_win_path] [expr {[xschem get ui_state] & 64}]]
    .menubar.file post [expr {[winfo rootx .] + 5}] [expr {[winfo rooty .] + 5}]; update
    set got [list [xschem get current_win_path] [expr {[xschem get ui_state] & 64}]]
    catch {.menubar.file unpost}; update
    typed $k 65307
    check "P5 a copy up in a separate window, a menu of the MAIN window posted: the separate window, with its           copy, stays the current context (current/its copy still up)" $got [list $k 64]
    check "P5.f the fixture: the separate window current with a copy up before the menu is posted" $pre [list $k 64]
    reset_all; tabbed 0
    set k [second]; set top [winfo toplevel $k]
    xschem new_schematic switch .drw; update
    xschem select_all; update
    typed .drw 99
    set pre [list [xschem get current_win_path] [expr {[xschem get ui_state] & 64}]]
    $top.menubar.file post [expr {[winfo rootx $top] + 5}] [expr {[winfo rooty $top] + 5}]; update
    set got [list [xschem get current_win_path] [expr {[xschem get ui_state] & 64}]]
    catch {$top.menubar.file unpost}; update
    typed .drw 65307
    check "M4 a copy up in the main window, a menu of a SEPARATE window posted: the main window, with its copy,           stays the current context (current/its copy still up)" $got {.drw 64}
    check "M4.f the fixture: the main window current with a copy up before the menu is posted" $pre {.drw 64}
}

# ================================================================================================
# Y -- a key acts on the window it is typed in
# ================================================================================================
band Y {
    ## The pointer is parked where no canvas is for Y1 to Y7 (a click on a title bar leaves it so):
    ## the keyboard decides then. Y8 puts it inside the current window's canvas.
    park
    check "Y.f the pointer is over no canvas for the rows that follow (the widget under it is not a canvas)" \
        [string match *.drw [under]] 0
    ## Y1: Ctrl-A (select all) typed in a second window while the main window is current
    foreach {tb tname} {0 off 1 on} {
        reset_all; tabbed $tb
        set k [second]
        xschem new_schematic switch .drw; update
        xschem unselect_all; unsel $k
        set pre [list [xschem get current_win_path] [nsel .drw] [nsel $k]]
        typed $k 97 4
        set cur [xschem get current_win_path]
        check "Y1.$tname tabbed interface $tname, Ctrl-A typed in a second window while the main window is current:\
               the second window becomes current and the selection is made THERE, none in the main window\
               (current/the second window has a selection/the main window's count; before: $pre)" \
            [list $cur [expr {[nsel $k] > 0}] [nsel .drw]] [list $k 1 0]
    }
    ## Y2: Ctrl-W typed in the second window asks about the second window's sheet
    reset_all; tabbed 0
    set k [second]; set top [winfo toplevel $k]; edit
    xschem new_schematic switch .drw; update
    set ::MB {}; set ::ANS cancel; set ::AS {}; set ::ASANS {}
    typed $k 119 4
    set got [list $::AS [llength $::MB] [winfo exists $top]]
    xschem new_schematic switch .drw; update
    lappend got [file tail [xschem get schname]]
    check "Y2 the main window clean and current, a second window edited, Ctrl-W typed in the second window,\
           Cancel: the question is about the SECOND window's sheet, nothing is dropped and the main window keeps\
           its sheet (it used to drop the main window's sheet unasked and move the second window's in)\
           (the question/other questions/the second window/the main window's sheet)" \
        $got [list [list [list bandgap.sch $k]] 0 1 tb_bandgap.sch]

    ## Y3: a key typed in the main window while a separate window is current reaches the tab in front
    reset_all; tabbed 1
    set t [tab2 $LV]
    set k [win2 $BG]
    ## the tab looked at last is the one in front: the second tab, as the user left it
    xschem unselect_all; unsel .drw; unsel $t
    xschem new_schematic switch $k; update
    set pre [list [xschem get current_win_path] [frontwin]]
    typed .drw 97 4
    set cur [xschem get current_win_path]
    check "Y3 tabbed interface on, a second tab in front in the main window, a separate window current, Ctrl-A\
           typed in the main window: the tab in FRONT becomes current and gets the selection, not the first tab\
           and not the separate window (current/front tab selected/separate window's count/first tab's count;\
           before: $pre)" \
        [list $cur [expr {[nsel $t] > 0}] [nsel $k] [nsel .drw]] [list $t 1 0 0]

    ## Y4: the key runs with the settings of the window it is typed in. `w` with the infix interface
    ## on starts a wire at the pointer at once (STARTWIRE, 1); with it off it waits for a click.
    reset_all; tabbed 0
    set k [second]
    set ::infix_interface 1; set ::persistent_command 0
    xschem new_schematic switch .drw; update
    set ::infix_interface 0; set ::persistent_command 0
    set pre [list [xschem get current_win_path] $::infix_interface]
    typed $k 119
    set got [list [xschem get current_win_path] $::infix_interface [expr {[xschem get ui_state] & 1}]]
    typed $k 65307
    xschem new_schematic switch .drw; update
    lappend got [expr {[xschem get ui_state] & 1}]
    check "Y4 the infix interface on in a second window and off in the main window, the main window current, `w`\
           typed in the second window: it runs with the SECOND window's setting, so its wire is started at once,\
           and nothing is started in the main window\
           (current/its infix setting/wire started there/wire started in the main window; before: $pre)" \
        $got [list $k 1 1 0]

    ## Y6 Y7: the keys Tk delivers. Y6 is a key bound on the canvas itself, which never reaches the
    ## engine's event entry (the Cadence-style profile binds several dozen such); Y7 one that does.
    reset_all; tabbed 0
    set k [second]
    xschem new_schematic switch .drw; update
    xschem unselect_all; unsel $k
    set ::Y6 -
    bind $k <Key-F8> {set ::Y6 [xschem get current_win_path]; break}
    focus -force $k; update
    set kbk [test_keyboard_where $k]
    set pre [list [xschem get current_win_path] $kbk]
    event generate $k <KeyPress-F8> -x 400 -y 300 -when now; update
    bind $k <Key-F8> {}
    check "Y6 a key bound on the canvas itself, typed in a second window that has the keyboard while the main           window is still current: the binding runs with the SECOND window current           (the context the binding saw; current and focus before the key: $pre)" $::Y6 $k
    check "Y6.f the fixture: the main window was current and the second window's canvas had the keyboard" \
        $pre [list .drw $k]
    xschem new_schematic switch .drw; update
    focus -force $k; update
    set kbk [test_keyboard_where $k]
    set pre [list [xschem get current_win_path] $kbk]
    event generate $k <KeyPress-a> -state 4 -x 400 -y 300 -when now
    event generate $k <KeyRelease-a> -state 4 -x 400 -y 300 -when now; update
    set cur [xschem get current_win_path]
    check "Y7 Ctrl-A typed the same way, through Tk: the selection is made in the second window, none in the           main window (current/the second window has a selection/the main window's count; before: $pre)" \
        [list $cur [expr {[nsel $k] > 0}] [nsel .drw]] [list $k 1 0]
    check "Y7.f the fixture: the main window was current and the second window's canvas had the keyboard" \
        $pre [list .drw $k]

    ## Y8: THE POINTER STILL DECIDES while it rests inside the current window's canvas. The pointer
    ## is really in the main canvas, the keyboard is given to the second window without moving it
    ## (what Alt-Tab does), and keys are typed there: the main window stays current and the key
    ## acts on it.
    reset_all; tabbed 0
    set k [second]
    wm geometry [winfo toplevel $k] 900x700+960+0; update
    xschem new_schematic switch .drw; update
    xschem unselect_all; unsel $k
    into .drw 400 300
    focus -force $k; update
    set kbk [test_keyboard_where $k]
    set pre [list [xschem get current_win_path] [under] $kbk]
    event generate $k <KeyPress-Shift_L> -x 400 -y 300 -when now
    event generate $k <KeyRelease-Shift_L> -x 400 -y 300 -when now; update
    set aftershift [xschem get current_win_path]
    event generate $k <KeyPress-a> -state 4 -x 400 -y 300 -when now
    event generate $k <KeyRelease-a> -state 4 -x 400 -y 300 -when now; update
    check "Y8 the pointer resting in the main canvas, the keyboard in a second window, Shift and then Ctrl-A typed\
           there: the pointer decides, as before: the main window stays current and gets the selection, the\
           second window none (current after Shift/current after Ctrl-A/the main window has a selection/the\
           second window's count; current, widget under the pointer and focus before: $pre)" \
        [list $aftershift [xschem get current_win_path] [expr {[nsel .drw] > 0}] [nsel $k]] [list .drw .drw 1 0]
    check "Y8.f the fixture: the main window current, the pointer really in its canvas, the keyboard in the\
           second window's" $pre [list .drw .drw $k]
    park

    ## Y9: a copy is up in the main window (STARTCOPY) and the pointer has left its canvas. A key
    ## typed in the second window does not take the context away: the copy across windows owns the
    ## switching then, and the main window would not get the context back from the pointer.
    reset_all; tabbed 0
    set k [second]
    xschem new_schematic switch .drw; update
    xschem select_all; update
    typed .drw 99
    set pre [list [xschem get current_win_path] [expr {[xschem get ui_state] & 64}] [string match *.drw [under]]]
    typed $k 65505
    set got [list [xschem get current_win_path] [expr {[xschem get ui_state] & 64}]]
    typed .drw 65307
    check "Y9 a copy up in the main window, the pointer over no canvas, a key typed in a second window: the main\
           window, with its copy, stays the current context (current/its copy still up; current, copy up,\
           pointer in a canvas before: $pre)" $got {.drw 64}
    check "Y9.f the fixture: the main window current with a copy up, the pointer over no canvas" $pre {.drw 64 0}

    ## Y10: where the tag of row Y6 stands on a schematic canvas: right after the waveform viewer's
    ## key door, ahead of the canvas's own bindings
    reset_all; tabbed 0
    set k [second]
    check "Y10 the first two binding tags of a schematic canvas, the main one and a second window's: the\
           viewer's key door, then the tag that makes the window a key is typed in current" \
        [list [lrange [bindtags .drw] 0 1] [lrange [bindtags $k] 0 1]] \
        [list [list [wviewer::key_door_tag] [key_window_tag]] [list [wviewer::key_door_tag] [key_window_tag]]]

    ## Y5 (holds what was so): while a window's prompt is up, a key from another canvas does not take
    ## the context away
    reset_all; tabbed 0
    set k [second]; set top [winfo toplevel $k]; edit
    xschem new_schematic switch .drw; update
    set ::MB {}; set ::ANS cancel
    set ::MBHOOK { xschem callback .drw 2 400 300 97 0 0 4 }
    press_close $k
    set ::MBHOOK {}
    check "Y5 a key typed through the main canvas while the second window's question is up: the second window is\
           still the context the question is answered in, and it stays (context while the question was\
           up/window)" \
        [list [lindex [lindex $::MB 0] 2] [winfo exists $top]] [list $k 1]
}

# ================================================================================================
# F -- the main canvas shows the tab in front
# ================================================================================================
band F {
    reset_all; tabbed 1
    set t [tab2 $LV]
    set k [win2 $BG]
    focus -force $k; update
    set kbk [test_keyboard_where $k]
    set pre [list [xschem get current_win_path] [frontwin] $kbk]
    xschem callback .drw 7 100 100 0 0 0 0; update
    set kbf1 [test_keyboard_first .drw 4000 $kbk]
    check "F1 tabbed interface on, a second tab in front in the main window, a separate window current, the\
           pointer comes back onto the main canvas: the tab in FRONT becomes current and stays in front (it\
           used to be the first tab, and the main window turned to it), and the keyboard goes to the main\
           canvas, the widget, not to the tab's path (current/sheet/tab in front/focus; before: $pre)" \
        [list [xschem get current_win_path] [file tail [xschem get schname]] [frontwin] $kbf1] \
        [list $t lvnand.sch $t .drw]

    xschem new_schematic switch $k; update
    xschem callback .drw 12 0 0 0 200 200 0; update
    check "F2 the same windows, the separate window current, an Expose of the main canvas: the separate window\
           is current again afterwards, the tab in front is still the one in front, and the main window's\
           title still names its sheet (current/tab in front/title names lvnand)" \
        [list [xschem get current_win_path] [frontwin] [string match *lvnand* [wm title .]]] \
        [list $k $t 1]

    xschem new_schematic switch $t; update
    xschem callback $k 12 0 0 0 200 200 0; update
    check "F3 the same windows, the tab in front current, an Expose of the SEPARATE window's canvas: the tab is\
           the current context again afterwards (current/sheet)" \
        [list [xschem get current_win_path] [file tail [xschem get schname]]] [list $t lvnand.sch]
    ## F4: the record of the tab in front can go stale. What Quit runs for the tabs closes the tab in
    ## front without moving the record, and the next separate window takes that tab's place and its
    ## path: the main canvas must still mean the main window's own sheet.
    reset_all; tabbed 1
    set t [tab2 $LV]
    xschem new_schematic destroy_all {}; update
    set k [win2 $BG]
    set pre [list $t $k [xschem get current_win_path]]
    xschem callback .drw 7 100 100 0 0 0 0; update
    check "F4 the tab in front closed with the other tabs, then a separate window opened in its place (same           path), the separate window current, the pointer comes onto the main canvas: the main window's           sheet becomes current, not the separate window that now carries the old tab's path           (current/sheet/what the main window shows; the tab, the window, current before: $pre)" \
        [list [xschem get current_win_path] [file tail [xschem get schname]] [frontwin]] \
        {.drw tb_bandgap.sch .drw}
    check "F4.f the fixture: the separate window took the closed tab's path" [expr {$t eq $k}] 1

    ## F5 F6: the tab menu LOOKS at a tab without showing it (Save, Edit netlist, the menu's own
    ## posting: a switch that does not draw, then one back). Started from a separate window, that
    ## visit used to leave the record on the tab it looked at: the main window's close button and
    ## menus then acted on a tab the canvas did not show, and the pointer coming back turned the
    ## window to it. Tabs: the first, t1 (lvnand, in front), t2 (bandgap, hidden); a separate
    ## window on bandgap_opamp current.
    foreach {row how} {F5 save F6 switches} {
        reset_all; tabbed 1
        set t1 [tab2 $LV]
        set t2 [tab2 $BG]
        xschem new_schematic switch $t1; update
        if {$row eq "F6"} { edit }
        set k [win2 $BO]; set top [winfo toplevel $k]
        set pre [list [xschem get current_win_path] [frontwin]]
        if {$how eq "save"} {
            ## the tab menu's Save entry for the hidden tab
            tab_ctx_cmd .tabs.[lindex [split $t2 .] 1] save; update
        } else {
            ## the two switches the menu makes when it is posted on the hidden tab
            xschem new_schematic switch $t2 {} 0
            xschem new_schematic switch $k {} 0; update
        }
        set got [list [xschem get current_win_path] [frontwin]]
        if {$row eq "F5"} {
            xschem callback .drw 7 100 100 0 0 0 0; update
            lappend got [xschem get current_win_path] [file tail [xschem get schname]]
            check "F5 a second tab in front, a third tab hidden, a separate window current, the tab menu's Save\
                   for the HIDDEN tab, then the pointer onto the main canvas: the record still names the tab in\
                   front, and that tab becomes current (current after the menu/tab in front/current after the\
                   pointer/sheet; before: $pre)" $got [list $k $t1 $t1 lvnand.sch]
        } else {
            set ::MB {}; set ::ANS cancel
            set ::AS {}; set ::ASLIST {}; set ::ASOVER {}; set ::ASANS {}
            set err [press_close .drw]
            lappend got $err [asked_names] $::AS $::ASOVER [xschem new_schematic ntabs]
            check "F6 the same tabs, the tab in front modified, the menu posted on the hidden tab (its two\
                   switches), then the main window's close button, Cancel: the question (`Ask Save`, issue\
                   2050) is about the tab in FRONT, over the main window, and nothing is closed (it used to\
                   close the hidden tab, unasked) (current after the menu/tab in front/err/the engine's\
                   box/question/the window it came up over/tabs and windows left; before: $pre)" \
                $got [list $k $t1 {} {} [list [list lvnand.sch $t1]] . 3]
        }
    }

    ## F7: the tab menu's Close for the hidden tab, answered Cancel. Nothing is closed and nothing
    ## was drawn, and the way back is a switch that draws: the record must still name the tab in
    ## front.
    reset_all; tabbed 1
    set t1 [tab2 $LV]
    set t2 [tab2 $BG]; edit
    xschem new_schematic switch $t1; update
    set k [win2 $BO]
    set pre [list [xschem get current_win_path] [frontwin]]
    set ::MB {}; set ::ANS cancel
    tab_ctx_cmd .tabs.[lindex [split $t2 .] 1] close; update
    set got [list [asked_names] [xschem get current_win_path] [frontwin] [xschem new_schematic ntabs]]
    xschem callback .drw 7 100 100 0 0 0 0; update
    lappend got [xschem get current_win_path]
    check "F7 a second tab in front, a third tab hidden and modified, a separate window current, the tab menu's\
           Close for the hidden tab answered Cancel: one question about it, nothing closed, the record still\
           names the tab in front, and the pointer onto the main canvas makes THAT tab current\
           (question/current/tab in front/tabs and windows/current after the pointer; before: $pre)" \
        $got [list [list [list bandgap.sch . $t2]] $k $t1 3 $t1]

    ## F8: a visit that STAYS. From a separate window a tab is made current without drawing and is
    ## then drawn (as `xschem load -window <tab>` does): the canvas shows that tab from then on.
    ## A later look at another tab from the separate window must come back to it, not to the tab
    ## that was in front before.
    reset_all; tabbed 1
    set t1 [tab2 $LV]
    set t2 [tab2 $BG]
    xschem new_schematic switch $t1; update
    set k [win2 $BO]
    xschem new_schematic switch $t2 {} 0
    xschem redraw; update
    xschem new_schematic switch $k; update
    set pre [list [xschem get current_win_path] [frontwin]]
    xschem new_schematic switch $t1 {} 0
    xschem new_schematic switch $k {} 0; update
    set got [list [frontwin]]
    xschem callback .drw 7 100 100 0 0 0 0; update
    lappend got [xschem get current_win_path] [file tail [xschem get schname]]
    check "F8 from a separate window a tab is made current without drawing and then drawn, so the canvas\
           shows it; back in the window, a look at another tab and back: the record names the tab that was\
           DRAWN, and the pointer onto the main canvas makes it current\
           (tab in front/current after the pointer/sheet; current and tab in front before the look: $pre)" \
        $got [list $t2 $t2 bandgap.sch]
}

# ================================================================================================
# X6 -- LAST: it leaves a context nothing can close
# ================================================================================================
band X6 {
    ## A toplevel destroyed from Tcl leaves its context behind. Closing it by path finds the context
    ## and no Tk window: nothing is closed, and the context that was current must be current again
    ## (the close switched to the one it was asked about).
    reset_all; tabbed 0
    set k [second]; set top [winfo toplevel $k]
    xschem new_schematic switch .drw; update
    destroy $top; update
    set ctx 0
    foreach w [xschem windows] { if {[lindex $w 0] eq $k} { set ctx 1 } }
    set ::MB {}; set ::ANS ok
    set r [xschem new_schematic destroy $k {}]; update
    check "X6 a window whose toplevel was destroyed from Tcl, closed by path from the main window: nothing is\
           asked, and the main window is still the current context with its sheet\
           (answer/prompts/current/sheet)" \
        [list $r [asked] [xschem get current_win_path] [file tail [xschem get schname]]] \
        [list 1 0 .drw tb_bandgap.sch]
    check "X6.f the fixture: the toplevel was gone and its context was still listed before the close" \
        [list [winfo exists $top] $ctx] {0 1}
}

reset_all
tabbed 1
} bigerr]} { puts "UNEXPECTED ERROR: $bigerr"; puts $::errorInfo; incr fail }

## The saved-geometry file goes back as the suite found it, and the exit below does not store
## the pinned main window into it (store_geom is what xschem's exit calls). Measured 2026-11-28
## with tests/headless/run_suites.sh, whose list shares one test HOME: after this suite and
## test_undo_dir_fail_1725, whose windows then opened on top of the pinned main window and were
## stored there as untitled-1.sch and untitled-2.sch, the IX-zoom rows of test_wave_viewer went
## red (they read the strip under the real pointer, and that suite's own untitled-1 window opened
## at the stored place); with the file put back they pass.
if {[lindex $::cow_geom0 0]} {
    set gfd [open $::cow_geom_file w]; puts -nonewline $gfd [lindex $::cow_geom0 1]; close $gfd
} else {
    file delete -force $::cow_geom_file
}
proc ::store_geom {args} {}
check "Z1 the saved-geometry file is as the suite found it (present, text)" [geom_now] $::cow_geom0

rename ::tk_messageBox {}; rename ::cow_real_mb ::tk_messageBox
catch {rename ::ask_save {}; rename ::cow_real_ask_save ::ask_save}

# `OVERALL: ok` is the completion sentinel tests/banner_rule.tcl's banner_complete requires;
# `RESULT:` stays LAST because summarize_all publishes a case's last RESULT line.
if {$fail == 0} { puts "OVERALL: ok ($npass checks)"
                  puts "RESULT: ALL PASS ($npass checks)" } \
else            { puts "RESULT: $fail FAILED ($npass passed)" }
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
