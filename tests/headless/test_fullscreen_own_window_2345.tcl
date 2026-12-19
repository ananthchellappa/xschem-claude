# test_fullscreen_own_window_2345.tcl -- issue 2345: the full-screen key and `xschem fullscreen
# <window>` act on their own window, and the step from full screen with the bars to the drawing
# area alone does not let the window go.
#
# Run:  tests/headless/run_suites.sh test_fullscreen_own_window_2345
#       (the display arm; with --nogui every row is a `skip:`; with --logdir group L runs too)
#
# What a designer saw (doc/claude/issues/2345-*.md): with two schematic windows, one at full
# screen, the second press of `\` let the window go for a moment; the window under the pointer
# then took the keyboard, and the two windows took it from each other in turns. And the key (or
# `xschem fullscreen <window>`) stepped the state and the bars of the window that was current
# at that instant, whatever window it was typed in or named.
#
# Rows (the suite's letter G and the issue's number):
#   G2345-C*  the command names a window while another one is current; a name that is no
#             window; no name; a tab named while another tab is in front
#   G2345-K*  the key typed in a window that is not the current one (the engine's own key
#             entry, as the canvas's binding calls it, and a real key); the current window
#             busy; a copy in hand in the current window
#   G2345-M*  the entry View > `Fullscreen` of a second window's own menu bar
#   G2345-N*  a window made from a window at full screen (a real key typed there, a tab taken
#             out of it), the pointer resting in that window's sheet and the new sheet's
#             remembered place larger than the screen: the new window is in front, is the
#             current one and has the keyboard; a real click at its place lands in it
#   G2345-T*  the turns: a second window at full screen, the pointer over the main window's
#             place, the second step: the changes of the current window counted, with a bound of
#             the row's own (it needs a window manager)
#   G2345-V*  the main window at full screen over a window of its own (as a Waveforms window
#             lies), the tabs on: six presses, the bars back at the third (a window manager)
#   G2345-Z*  what the step to the drawing area alone leaves: the window never smaller than
#             the screen on the way (a window manager), the drawing area, the full zoom
#   G2345-X*  a tab and a window closed at the drawing area alone: the window that stays
#   G2345-L*  with the session log (--logdir): the window the command made current has its
#             line before the next line of work, and that log given again in a fresh xschem
#             ends as the session did
#
# Every row reads the state (`fullscreen`, kept per window), the bar the window carries and its
# status bar, and whether the window's frame is at full screen, of BOTH windows.
#
# Seen red on the code before the cure: doc/claude/left_1915_batch/receipts/R15-G-fix.md.
source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
    global fail npass
    if {$got eq $exp} { puts "ok:   $name"; incr npass } \
    else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
proc group {name script} {
    if {[catch {uplevel 1 $script} e] == 1} {
        puts "FAIL: group $name ABORTED -> $e : FAIL"
        puts $::errorInfo
        incr ::fail
    }
}
set no_recent_files 1
set ::autosave_backup 0
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set scratch [test_scratch fullscreen_own_window_2345]
catch {test_sim_registry_isolate}
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set FX [file join $scratch files] ; file mkdir $FX
set T1 [file join $FX tb.sch] ; set T2 [file join $FX t2.sch]
wfile $T1 "$head\nC {devices/res} 200 0 0 0 {name=R1 value=1k}\nC {devices/res} 400 100 0 0 {name=R5 value=5k}"
wfile $T2 "$head\nC {devices/res} 200 0 0 0 {name=R2 value=2k}"
wfile [file join $FX library.defs] "DEFINE devices [file join $repo xschem_libs_newsym devices]"
set ::XSCHEM_LIBRARY_DEFS [file join $FX library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}

set ALL {G2345-O1 G2345-C1 G2345-C2 G2345-C3 G2345-C4 G2345-K1 G2345-K2 G2345-K3 G2345-K4 G2345-K5 G2345-K6 G2345-M1 G2345-N1 G2345-N2 G2345-N3 G2345-N4 G2345-N5 G2345-N6 G2345-N7 G2345-N8 G2345-T1 G2345-V1 G2345-V2 G2345-Z1 G2345-Z2 G2345-X1 G2345-X2 G2345-L1 G2345-L2}

# ---------------------------------------------------------------------------------------
# the window manager that is live, by its own word ({} where none is)
proc wmname {} {
    set r {}
    catch {
        set id [exec sh -c {xprop -root _NET_SUPPORTING_WM_CHECK 2>/dev/null | sed 's/.*# //'}]
        set r [exec sh -c "xprop -id $id _NET_WM_NAME 2>/dev/null"]
        if {![regexp {= "(.*)"} $r -> r]} { set r {} }
    }
    return $r
}
# THE BOUND OF EVERY ROW: each change of the current window is counted (every switch that
# carries the Tcl settings calls housekeeping_ctx). Past the limit a row armed, the pointer
# stops picking the window (mouse_follows_focus off), which ends the turns of issue 2345: the
# row is then red by its count, and the `update` it stands in comes back.
set ::NSW 0 ; set ::NSWLIM 1000000 ; set ::STOPPED 0
proc swcount {args} {
    incr ::NSW
    if {$::NSW >= $::NSWLIM && $::mouse_follows_focus} { set ::STOPPED 1 ; set ::mouse_follows_focus 0 }
}
# a row's bound armed: the count so far
proc arm {{more 60}} { set ::STOPPED 0 ; set ::mouse_follows_focus $::MFF0 ; set ::NSWLIM [expr {$::NSW + $more}] ; return $::NSW }
# the windows' sizes, frames and the current window stand still (8 rounds alike), with a bound
proc settle {{ms 3000}} {
    set t0 [clock milliseconds] ; set last {} ; set same 0
    while {[clock milliseconds] - $t0 < $ms && $same < 8} {
        catch {update} ; after 25
        set g [list [xschem get current_win_path]]
        foreach top {. .x1} { if {[winfo exists $top]} { lappend g [winfo width $top] [winfo height $top] [wm attributes $top -fullscreen] } }
        if {$g eq $last} { incr same } else { set same 0 ; set last $g }
    }
}
# a window's frame at full screen (1) or not (0), waited for with a bound where a window
# manager is live; without one no frame goes to full screen
proc frame_is {top want} {
    if {$::WM eq {}} { settle 600 ; return }
    for {set i 0} {$i < 120 && [wm attributes $top -fullscreen] != $want} {incr i} { catch {update} ; after 25 }
    settle
}
# a window's own `fullscreen`: the variable where the window is the current one, else its record
proc fsof {c} {
    if {[xschem get current_win_path] eq $c} { return $::fullscreen }
    if {[info exists ::tctx::${c}(fullscreen)]} { return [set ::tctx::${c}(fullscreen)] }
    return -
}
# of one window: its `fullscreen`, the bar it carries, its status bar on the screen, its frame
# at full screen
proc one {top c} {
    set sb [expr {$top eq {.} ? {.statusbar} : "$top.statusbar"}]
    return [list [fsof $c] [$top cget -menu] [winfo ismapped $sb] [wm attributes $top -fullscreen]]
}
# the current window, then the main window and the second one
proc both {} { return [list [xschem get current_win_path] [one . .drw] [one .x1 .x1.drw]] }
# of window $c's sheet, read there and the current window put back: the devices by name, and
# what is selected by name
proc sheet {c} {
    set cur [xschem get current_win_path]
    if {$cur ne $c} { catch {xschem new_schematic switch $c {} 0} }
    set o {}
    for {set i 0} {$i < [xschem get instances]} {incr i} { lappend o [xschem getprop instance $i name] }
    set r [list [lsort $o] [lsort [xschem selected_set]]]
    if {$cur ne $c} { catch {xschem new_schematic switch $cur {} 0} }
    return $r
}
# THE STEP BACK WITH THE FRAME BACK INSIDE THE KEY'S TURN. Under a window manager the frame
# mostly comes back to its own size after the key's turn has ended, and the Enter of the
# window the pointer then rests in does what the end of the key's turn would have done; now
# and then it comes back inside the turn. Armed by a row, this holds the end of the step
# back (toggle_fullscreen() calls fullscreen_stepped last), with no event served, until the
# X server itself says the pointer rests over the main sheet again: the end of the key's
# turn then finds the pointer there every time. With no window manager it waits for nothing.
set ::BACK_HELD 0
proc hold_step_back {args} {
    if {!$::BACK_HELD || $::WM eq {}} return
    for {set i 0} {$i < 120 && [winfo containing [winfo pointerx .] [winfo pointery .]] ne {.drw}} {incr i} { after 25 }
}
# the real pointer where no window of this xschem lies (the screen's lower right corner)
proc park {} {
    event generate . <Motion> -warp 1 -x [expr {[winfo screenwidth .] - 3 - [winfo rootx .]}] -y [expr {[winfo screenheight .] - 3 - [winfo rooty .]}]
    catch {update} ; catch {update}
}
# the real pointer at a place of the screen
proc ptr_at {x y} {
    event generate . <Motion> -warp 1 -x [expr {$x - [winfo rootx .]}] -y [expr {$y - [winfo rooty .]}]
    catch {update} ; catch {update}
}
proc under {} { return [winfo containing [winfo pointerx .] [winfo pointery .]] }
# the real pointer into canvas $c (the server's own Enter): 1 where its window became current
proc into {c} {
    catch {raise [winfo toplevel $c]} ; catch {update}
    # from another place first: a pointer that already rests there makes no Enter
    park
    ptr_at [expr {[winfo rootx $c] + [winfo width $c] / 2}] [expr {[winfo rooty $c] + [winfo height $c] / 2}]
    for {set i 0} {$i < 120 && [xschem get current_win_path] ne $c} {incr i} { catch {update} ; after 25 }
    return [expr {[xschem get current_win_path] eq $c}]
}
# the keyboard in widget $w, waited for with a bound: 1, or the widget that has it
proc kbd {w} {
    catch {wm deiconify [winfo toplevel $w]}
    for {set k 0} {$k < 100} {incr k} {
        catch {focus -force $w} ; catch {update}
        if {[focus] eq $w} { return 1 }
        after 50
    }
    return [focus]
}
# 1 where the status line of window $top holds the sentence of a step that was refused (with
# the Command window's tail where there is one); else what the line holds
proc refused_said {top} {
    set t {} ; catch {set t [$top.statusbar.1 cget -text]}
    return [expr {[string match {Full screen was not changed: finish the command in hand or press Escape, then do it again*} $t] ? 1 : $t}]
}
# the full-screen key through the engine's own key entry, as the binding of canvas $c calls it
proc bs {c} { catch {xschem callback $c 2 300 300 92 0 0 0} ; catch {update} }
# every window back at its own size with its bars, each by its own name while it is current
proc home {} {
    foreach c {.x1.drw .drw} {
        if {$c ne {.drw} && ![winfo exists $c]} continue
        catch {xschem set semaphore 0}
        catch {xschem new_schematic switch $c {} 0}
        for {set k 0} {$k < 3 && $::fullscreen != 0} {incr k} { catch {xschem fullscreen $c} ; settle 1500 }
        set top [winfo toplevel $c]
        if {$::WM ne {} && [wm attributes $top -fullscreen]} { catch {wm attributes $top -fullscreen 0} ; settle 1500 }
    }
}
# two windows side by side, the tabs off: the second window's canvas ({} where none came)
proc two_windows {} {
    set ::tabbed_interface 0 ; setup_tabbed_interface
    wm geometry . 640x480+40+60 ; catch {update}
    xschem new_schematic create {} $::T2 ; catch {update}
    set w [xschem get current_win_path]
    if {$w eq {.drw} || [xschem get top_path] eq {}} { return {} }
    wm geometry [xschem get top_path] 600x420+800+60 ; catch {update}
    settle 1500
    return $w
}
# the second window (or tab) closed unasked, the main window current
proc close_second {w} {
    catch {xschem set semaphore 0}
    catch { xschem new_schematic switch $w {} 0 ; xschem set_modify 0 ; xschem new_schematic destroy $w {} 0 }
    catch {xschem new_schematic switch .drw {} 0} ; catch {update}
}
# the same pick, with what the entry's command answered: {found rc message}
proc pick_rc {top label} {
    set bar [$top cget -menu]
    if {$bar eq {}} { return {0 - -} }
    set n [$bar index end]
    for {set i 0} {$i <= $n} {incr i} {
        if {[$bar type $i] ne {cascade}} continue
        set m [$bar entrycget $i -menu]
        if {[catch {$m index $label} j] || $j eq {none}} continue
        catch {uplevel #0 [$m cget -postcommand]}
        set rc [catch {$m invoke $j} e] ; catch {update}
        return [list 1 $rc $e]
    }
    return {0 - -}
}
# a pick of an entry in the bar a window carries, as the menu makes it: the -postcommand of
# the menu the entry is in, then the entry (1 where the entry was found)
proc pick_in_bar {top label} {
    set bar [$top cget -menu]
    if {$bar eq {}} { return 0 }
    set n [$bar index end]
    for {set i 0} {$i <= $n} {incr i} {
        if {[$bar type $i] ne {cascade}} continue
        set m [$bar entrycget $i -menu]
        if {[catch {$m index $label} j] || $j eq {none}} continue
        catch {uplevel #0 [$m cget -postcommand]} ; catch {$m invoke $j} ; catch {update}
        return 1
    }
    return 0
}

if {!$GUI} {
    puts "skip: $ALL there is no display: no window has a frame, a bar or a pointer (they run on the display arm and with --logdir)"
} else {
    set WM [wmname]
    set FS [expr {$WM ne {} ? 1 : 0}]   ;# a frame at full screen reads 1 only where a window manager is live
    set MFF0 $::mouse_follows_focus
    set TAB0 $::tabbed_interface
    puts "say: the screen is [winfo screenwidth .]x[winfo screenheight .]; the window manager live is {$WM}; mouse_follows_focus $MFF0, tabbed_interface $TAB0"
    trace add execution housekeeping_ctx enter swcount
    foreach b {tk_messageBox ask_save already_open_question} { if {[llength [info commands ::$b]]} { rename ::$b ::${b}_g2345 } }
    proc ::tk_messageBox {args} { return ok }
    proc ::ask_save {args} { return yes }
    proc ::already_open_question {args} { return ok }
    xschem load $T1 ; catch {update}

    # -----------------------------------------------------------------------------------
    # ONE WINDOW AND NOTHING ELSE MADE YET: the main window by its own name. This group is
    # the first on purpose: no second window and no tab has been made in this session.
    group O {
        park
        set made [list [llength [info commands .x*.drw]] [xschem get current_win_path]]
        set got {}
        set rc [catch {xschem fullscreen .drw} e] ; frame_is . $FS
        lappend got [list $rc $e [lrange [one . .drw] 0 0] [wm attributes . -fullscreen]]
        # the entry does not take the bars off: from the first step it goes back
        set pk [pick_rc . Fullscreen] ; frame_is . 0
        lappend got [list $pk [lrange [one . .drw] 0 0] [wm attributes . -fullscreen]]
        set rc [catch {xschem fullscreen [xschem get current_win_path]} e] ; frame_is . $FS
        lappend got [list $rc $e [lrange [one . .drw] 0 0] [wm attributes . -fullscreen]]
        check "G2345-O1 IN A SESSION WITH ONE WINDOW, NOTHING ELSE MADE YET, THE MAIN WINDOW IS STEPPED BY ITS OWN NAME: `xschem fullscreen .drw` goes to full screen with the bars, the entry View > `Fullscreen` of its bar (its own command) brings it back, and `xschem fullscreen` with the answer of `xschem get current_win_path` steps it again: no error from any of the three (no other window of this session, the current window; the command: raised, its answer, the step, the frame; the entry: found, raised, its answer, then the step and the frame; the command with the current window's name)" \
            [list $made $got] [list {0 .drw} [list [list 0 {} 1 $FS] [list {1 0 {}} 0 0] [list 0 {} 1 $FS]]]
        home
    }

    # -----------------------------------------------------------------------------------
    # THE COMMAND NAMES A WINDOW
    group C {
        set w [two_windows]
        park ; arm
        catch {xschem new_schematic switch .drw} ; catch {update}
        set pre [both]
        set got {}
        set rc [catch {xschem fullscreen .x1.drw} e] ; frame_is .x1 $FS ; lappend got [list $rc [both]]
        catch {xschem new_schematic switch .drw {} 0}
        set rc [catch {xschem fullscreen .x1.drw} e] ; settle ; lappend got [list $rc [both]]
        catch {xschem new_schematic switch .drw {} 0}
        set rc [catch {xschem fullscreen .x1.drw} e] ; frame_is .x1 0 ; lappend got [list $rc [both]]
        check "G2345-C1 `xschem fullscreen .x1.drw` GIVEN THREE TIMES, THE MAIN WINDOW CURRENT BEFORE EACH: the second window goes to full screen with its bars, to the drawing area alone, and back; the main window keeps its state and its bars (before: the current window, then of the main and of the second window `fullscreen`, the bar, the status bar, the frame at full screen; after each call: raised, the same)" \
            [list $w $pre $got] \
            [list .x1.drw [list .drw {0 .menubar 1 0} {0 .x1.menubar 1 0}] [list \
                [list 0 [list .x1.drw {0 .menubar 1 0} [list 1 .x1.menubar 1 $FS]]] \
                [list 0 [list .x1.drw {0 .menubar 1 0} [list 2 {} 0 $FS]]] \
                [list 0 [list .x1.drw {0 .menubar 1 0} {0 .x1.menubar 1 0}]]]]
        home
        catch {xschem new_schematic switch .drw} ; catch {update}
        set pre [both]
        set rc [catch {xschem fullscreen .x9.drw} e] ; settle 800
        set rc2 [catch {xschem fullscreen {}} e2] ; settle 800
        check "G2345-C2 A NAME THAT IS NO WINDOW OF THE SESSION IS REFUSED WITH A SENTENCE AND CHANGES NOTHING, an empty name too (raised; the sentence; raised; the sentence; both windows the same after as before)" \
            [list $rc $e $rc2 $e2 [expr {[both] eq $pre}]] \
            [list 1 {xschem fullscreen: '.x9.drw' is not a window of this session (`xschem tab_list` lists them); nothing changed} 1 {xschem fullscreen: '' is not a window of this session (`xschem tab_list` lists them); nothing changed} 1]
        home
        catch {xschem new_schematic switch .x1.drw} ; catch {update}
        set rc [catch {xschem fullscreen} e] ; frame_is .x1 $FS
        set got [list $rc [both]]
        check "G2345-C3 `xschem fullscreen` WITH NO NAME ACTS ON THE CURRENT WINDOW, here the second one: its own frame, its own state; the main window's frame stays (raised; the current window, the main window, the second window)" \
            $got [list 0 [list .x1.drw {0 .menubar 1 0} [list 1 .x1.menubar 1 $FS]]]
        home
        close_second $w
        # the tabs on: a second tab named while the first is in front
        set ::tabbed_interface 1 ; setup_tabbed_interface ; catch {update}
        set t2 {}
        catch { xschem new_schematic create {} $::T2 ; update ; set t2 [xschem get current_win_path] }
        catch {xschem new_schematic switch .drw} ; catch {update}
        set pre [list [xschem get current_win_path] $::fullscreen [. cget -menu] [wm attributes . -fullscreen]]
        set rc [catch {xschem fullscreen $t2} e] ; frame_is . $FS
        set got [list $rc [xschem get current_win_path] [xschem get drw_front_win] $::fullscreen [. cget -menu] [wm attributes . -fullscreen]]
        for {set k 0} {$k < 3 && $::fullscreen != 0} {incr k} { catch {xschem fullscreen} ; settle 1500 }
        frame_is . 0
        lappend got [list $::fullscreen [. cget -menu] [wm attributes . -fullscreen]]
        close_second $t2
        check "G2345-C4 THE TABS ON, A SECOND TAB NAMED WHILE THE FIRST IS IN FRONT: that tab comes in front and the main window, which shows it, goes to full screen (a second tab was made; before: the tab in front, `fullscreen`, the bar, the frame; after: raised, the current tab, the tab in front, `fullscreen`, the bar, the frame; and back at its own size)" \
            [list [expr {$t2 ni {{} .drw}}] $pre $got] \
            [list 1 {.drw 0 .menubar 0} [list 0 $t2 $t2 1 .menubar $FS {0 .menubar 0}]]
        set ::tabbed_interface $TAB0 ; setup_tabbed_interface ; catch {update}
    }

    # -----------------------------------------------------------------------------------
    # THE KEY TYPED IN A WINDOW THAT IS NOT THE CURRENT ONE
    group K {
        set w [two_windows]
        arm
        # the pointer rests in the main window's sheet (the main window is current), the
        # keyboard is in the second window
        set a [into .drw] ; set kb [kbd .x1.drw] ; catch {update}
        set pre [list $a $kb [under] [both]]
        set got {}
        bs .x1.drw ; frame_is .x1 $FS ; lappend got [both]
        # where the pointer lies now: over the second window where it went to full screen
        # (that window is then the current one); where no window manager is live it still
        # rests in the main window's sheet, and the main window is the current one again
        # (the pointer decides again after the key: issue 2351)
        set over [under]
        bs .x1.drw ; settle ; lappend got [both]
        bs .x1.drw ; frame_is .x1 0 ; lappend got [list [one . .drw] [one .x1 .x1.drw]]
        check "G2345-K1 THE KEY `\\` TYPED IN THE SECOND WINDOW WHILE THE POINTER RESTS IN THE MAIN WINDOW'S SHEET AND THE MAIN WINDOW IS CURRENT (the engine's key entry, as the second window's canvas calls it), three times: the second window goes to full screen with its bars, to the drawing area alone, and back; the main window keeps its state and its bars (before: the main window current, the keyboard in the second window, the pointer over, both windows; the pointer over after the first press; after each press)" \
            [list $pre $over $got] \
            [list [list 1 1 .drw [list .drw {0 .menubar 1 0} {0 .x1.menubar 1 0}]] [expr {$FS ? {.x1.drw} : {.drw}}] [list \
                [list [expr {$FS ? {.x1.drw} : {.drw}}] {0 .menubar 1 0} [list 1 .x1.menubar 1 $FS]] \
                [list [expr {$FS ? {.x1.drw} : {.drw}}] {0 .menubar 1 0} [list 2 {} 0 $FS]] \
                [list {0 .menubar 1 0} {0 .x1.menubar 1 0}]]]
        home
        # the same with a REAL key
        set RK [file join $::here real_keys.py]
        set probe {} ; catch {exec python3 $RK $::env(DISPLAY) probe} probe
        if {![string match {real_keys: ok*} $probe]} {
            puts "skip: G2345-K2 G2345-K6 the rows with a real key need python3 and the X server's XTEST ([string range $probe 0 120])"
        } else {
            arm
            set a [into .drw] ; set kb [kbd .x1.drw] ; catch {update}
            set pre [list $a $kb [under] [both]]
            catch {exec python3 $RK $::env(DISPLAY) run k:backslash}
            for {set i 0} {$i < 120 && [fsof .x1.drw] ne {1} && [fsof .drw] ne {1}} {incr i} { catch {update} ; after 25 }
            frame_is .x1 $FS
            check "G2345-K2 THE SAME WITH A REAL KEY (made by the X server; it goes to the window that has the keyboard): the second window goes to full screen with its bars, the main window keeps its state (before; after the key)" \
                [list $pre [both]] \
                [list [list 1 1 .drw [list .drw {0 .menubar 1 0} {0 .x1.menubar 1 0}]] [list [expr {$FS ? {.x1.drw} : {.drw}}] {0 .menubar 1 0} [list 1 .x1.menubar 1 $FS]]]
            home
            # THREE real keys: the walk of the window they are typed in, a device selected
            # in each sheet, and the Delete key after the third
            arm
            catch {xschem new_schematic switch .x1.drw {} 0} ; xschem unselect_all ; xschem select instance R2 ; catch {update}
            catch {xschem new_schematic switch .drw {} 0} ; xschem unselect_all ; xschem select instance R1 ; catch {update}
            set a [into .drw] ; set kb [kbd .x1.drw] ; catch {update}
            set pre [list $a $kb [under] [both]]
            trace add execution fullscreen_stepped leave ::hold_step_back
            set got {}
            foreach want {1 2 0} {
                set ::BACK_HELD [expr {$want == 0}]
                catch {exec python3 $RK $::env(DISPLAY) run k:backslash}
                for {set i 0} {$i < 120 && [fsof .x1.drw] ne $want} {incr i} { catch {update} ; after 25 }
                frame_is .x1 [expr {$want ? $FS : 0}]
                lappend got [list [one . .drw] [one .x1 .x1.drw]]
            }
            set ::BACK_HELD 0
            trace remove execution fullscreen_stepped leave ::hold_step_back
            settle 800
            set end [list [xschem get current_win_path] [focus] [under]]
            catch {exec python3 $RK $::env(DISPLAY) run k:Delete}
            settle 800
            check "G2345-K6 THREE REAL KEYS `\\` WITH THE KEYBOARD IN THE SECOND WINDOW AND THE POINTER RESTING IN THE MAIN WINDOW'S SHEET, a device selected in each sheet: the second window walks 1, 2, 0 and the main window keeps step 0 with its bars at every press; after the third press the main window, where the pointer rests, is the current one and has the keyboard, and the Delete key typed then takes the device selected in the MAIN sheet (before; after each press: the main window, the second; after the third: the current window, the keyboard, the window under the pointer; after Delete: the main sheet's devices and what is selected, the second sheet's)" \
                [list $pre $got $end [list [sheet .drw] [sheet .x1.drw]]] \
                [list [list 1 1 .drw [list .drw {0 .menubar 1 0} {0 .x1.menubar 1 0}]] [list \
                    [list {0 .menubar 1 0} [list 1 .x1.menubar 1 $FS]] \
                    [list {0 .menubar 1 0} [list 2 {} 0 $FS]] \
                    [list {0 .menubar 1 0} {0 .x1.menubar 1 0}]] \
                    {.drw .drw .drw} [list {R5 {}} {R2 R2}]]
            catch {xschem new_schematic switch .drw {} 0} ; catch {xschem undo} ; catch {xschem unselect_all} ; catch {xschem set_modify 0}
            catch {xschem new_schematic switch .x1.drw {} 0} ; catch {xschem unselect_all} ; catch {xschem new_schematic switch .drw {} 0}
            home
        }
        # the current window is busy: the window the key was typed in cannot be made current
        arm
        set a [into .drw] ; set kb [kbd .x1.drw] ; catch {update}
        set pre [both]
        catch {xschem set semaphore 1}
        bs .x1.drw ; settle 800
        set said [refused_said .x1]
        catch {.x1.statusbar.1 configure -text {}}   ;# the label emptied: the command is to say it again
        set rc [catch {xschem fullscreen .x1.drw} e] ; settle 800
        set busy [both]
        catch {xschem set semaphore 0}
        check "G2345-K3 WHILE A COMMAND IS UNDER WAY IN THE CURRENT WINDOW the window the key was typed in cannot be made current: the key changes nothing in either window and says so in that window's status line; the command naming it does the same and raises no error (before; after the key and the command the same; the status line of the second window after the key; raised; the command's answer; the status line after the command)" \
            [list $pre [expr {$busy eq $pre}] $said $rc $e [refused_said .x1]] \
            [list [list .drw {0 .menubar 1 0} {0 .x1.menubar 1 0}] 1 1 0 {} 1]
        home
        # a copy rides the pointer in the current window (the key `c` there): no window is
        # made current away from it, as at the key's door and the menus'
        arm
        set a [into .drw] ; catch {xschem select_all} ; catch {update}
        catch {xschem callback .drw 2 300 300 99 0 0 0} ; catch {update}
        set pre [list [expr {([xschem get ui_state] & 64) != 0}] [both]]
        set rc [catch {xschem fullscreen .x1.drw} e] ; settle 800
        set said4 [refused_said .x1]
        set got [list [expr {([xschem get ui_state] & 64) != 0}] [both]]
        catch {xschem callback .drw 2 300 300 65307 0 0 0} ; catch {xschem unselect_all} ; catch {update}
        check "G2345-K4 WHILE A COPY RIDES THE POINTER IN THE CURRENT WINDOW the command naming another window changes nothing, says so in that window's status line and raises no error: the copy stays in hand in its window (before: a copy is in hand, both windows; raised; the command's answer; the status line of the second window; after: the same)" \
            [list $pre $rc $e $said4 [expr {$got eq $pre}]] \
            [list [list 1 [list .drw {0 .menubar 1 0} {0 .x1.menubar 1 0}]] 0 {} 1 1]
        # the copy is put down (the Escape above): the same command now steps the window,
        # and the sentence of the step that was refused does not stand over it
        set up [refused_said .x1]
        set rc [catch {xschem fullscreen .x1.drw} e] ; frame_is .x1 $FS
        check "G2345-K5 A STEP THAT IS MADE TAKES THE SENTENCE OF THE REFUSED ONE DOWN: with the copy put down the same command steps the second window, and its status line no longer says that full screen was not changed (the sentence was still there before the step; raised; the second window's step; the sentence there after it)" \
            [list $up $rc [fsof .x1.drw] [expr {[refused_said .x1] eq {1}}]] [list 1 0 1 0]
        home
        close_second $w
        set ::tabbed_interface $TAB0 ; setup_tabbed_interface ; catch {update}
    }

    # -----------------------------------------------------------------------------------
    # THE ENTRY OF A SECOND WINDOW'S OWN MENU BAR
    group M {
        set w [two_windows]
        park ; arm
        catch {xschem new_schematic switch .drw} ; catch {update}
        set got {}
        lappend got [pick_in_bar .x1 Fullscreen] ; frame_is .x1 $FS ; lappend got [both]
        catch {xschem new_schematic switch .drw {} 0}
        lappend got [pick_in_bar .x1 Fullscreen] ; frame_is .x1 0 ; lappend got [list [one . .drw] [one .x1 .x1.drw]]
        check "G2345-M1 View > `Fullscreen` PICKED IN THE SECOND WINDOW'S OWN BAR WHILE THE MAIN WINDOW IS CURRENT (the menu's own -postcommand, then the entry), twice: the second window goes to full screen with its bars and back (the entry does not take the bars off); the main window keeps its state and its bars (picked, the current window and both windows; picked, both windows)" \
            $got [list 1 [list .x1.drw {0 .menubar 1 0} [list 1 .x1.menubar 1 $FS]] 1 [list {0 .menubar 1 0} {0 .x1.menubar 1 0}]]
        home
        close_second $w
        set ::tabbed_interface $TAB0 ; setup_tabbed_interface ; catch {update}
    }

    # -----------------------------------------------------------------------------------
    # A WINDOW MADE FROM A WINDOW AT FULL SCREEN. The new sheet has a place in the file of
    # remembered places that is larger than this screen (a designer's file, written on a
    # larger screen), and the pointer rests in the sheet of the window the new one is made
    # from, at a place that larger place covers and the new window's own place does not.
    group N {
        set RK [file join $::here real_keys.py]
        set probe {} ; catch {exec python3 $RK $::env(DISPLAY) probe} probe
        if {![string match {real_keys: ok*} $probe]} {
            puts "skip: G2345-N1 G2345-N2 G2345-N3 G2345-N4 G2345-N5 G2345-N6 G2345-N7 G2345-N8 the rows with a real key need python3 and the X server's XTEST ([string range $probe 0 120])"
        } else {
            set sw [winfo screenwidth .] ; set sh [winfo screenheight .]
            set UCD0 $::USER_CONF_DIR
            set ::USER_CONF_DIR [file join $scratch conf_n] ; file mkdir $::USER_CONF_DIR
            set big [expr {$sw - 59}]x[expr {$sh + 272}]+844+183
            # a sheet with no file is remembered by its name, a sheet of a file by the file's whole path
            set places "untitled.sch $big\nuntitled-1.sch $big\n[list $::T2 $big]"
            set RX [expr {$sw - 204}] ; set RY 300
            set KB0 [bind .drw <Control-Key-n>]
            bind .drw <Control-Key-n> {xschem new_schematic create_window {} {} ; break}
            set ::tabbed_interface 0 ; setup_tabbed_interface
            wm geometry . 640x480+[expr {$sw - 700}]+100 ; catch {update} ; settle 1500
            foreach {row step} {G2345-N1 1 G2345-N3 2} {
                wfile [file join $::USER_CONF_DIR geometry] $places
                arm
                catch {xschem new_schematic switch .drw {} 0}
                for {set k 0} {$k < $step} {incr k} { catch {xschem fullscreen .drw} ; frame_is . $FS }
                park ; ptr_at $RX $RY
                for {set i 0} {$i < 120 && [under] ne {.drw}} {incr i} { catch {update} ; after 25 }
                set kb [kbd .drw] ; catch {update}
                set pre [list [fsof .drw] [under] $kb [llength [info commands .x*.drw]]]
                catch {exec python3 $RK $::env(DISPLAY) run k:Control_L+n}
                for {set i 0} {$i < 160 && ![winfo exists .x1.drw]} {incr i} { catch {update} ; after 25 }
                settle 2500
                set got [list [winfo exists .x1.drw] [xschem get current_win_path] [focus] [lindex [wm stackorder .] end] [under]]
                check "$row A REAL KEY TYPED IN THE MAIN WINDOW AT STEP $step OF FULL SCREEN MAKES A NEW WINDOW, the pointer resting in the main window's sheet: the new window is the current one, has the keyboard and is in front of the main window; the pointer still rests where it did (before: the main window's step, the window under the pointer, the keyboard in the main sheet, second windows; after: the new window is there, the current window, the keyboard, the window in front, the window under the pointer)" \
                    [list $pre $got] [list [list $step .drw 1 0] {1 .x1.drw .x1.drw .x1 .drw}]
                if {$step == 1 && [winfo exists .x1.drw]} {
                    # a click where the new window is
                    set mx [expr {[winfo rootx .x1] + [winfo width .x1] / 2}] ; set my [expr {[winfo rooty .x1] + [winfo height .x1] / 2}]
                    catch {exec python3 $RK $::env(DISPLAY) run m:$mx,$my w:300 b:1}
                    settle 1500
                    check "G2345-N2 A REAL CLICK AT THE MIDDLE OF THE NEW WINDOW'S PLACE LANDS IN THE NEW WINDOW (the window under the pointer there, the current window and the keyboard after the click)" \
                        [list [under] [xschem get current_win_path] [focus]] {.x1.drw .x1.drw .x1.drw}
                }
                if {[winfo exists .x1.drw]} { close_second .x1.drw }
                home
            }
            # A PRESS IN THE OLDER WINDOW WHILE THE NEW ONE IS THE CURRENT ONE. The pointer never
            # left the main window's sheet, so no Enter says where it is: the press itself has
            # to. The main window at its own size; the device is the one in the right half of
            # its sheet, where the new window does not lie.
            foreach {row what} {G2345-N5 click G2345-N6 wire} {
                wfile [file join $::USER_CONF_DIR geometry] $places
                arm
                catch {xschem new_schematic switch .drw {} 0} ; catch {xschem unselect_all} ; catch {update}
                lassign [lrange [lindex [split [xschem instance_bbox R5] \n] 0] 1 4] bx1 by1 bx2 by2
                set z [xschem get zoom]
                set dx [expr {[winfo rootx .drw] + int(round((($bx1 + $bx2) / 2.0 + [xschem get xorigin]) / $z))}]
                set dy [expr {[winfo rooty .drw] + int(round((($by1 + $by2) / 2.0 + [xschem get yorigin]) / $z))}]
                park ; ptr_at $RX $RY
                for {set i 0} {$i < 120 && [under] ne {.drw}} {incr i} { catch {update} ; after 25 }
                set kb [kbd .drw] ; catch {update}
                catch {exec python3 $RK $::env(DISPLAY) run k:Control_L+n}
                for {set i 0} {$i < 160 && ![winfo exists .x1.drw]} {incr i} { catch {update} ; after 25 }
                settle 2500
                set pre [list [winfo exists .x1.drw] [xschem get current_win_path] [focus] [winfo containing $dx $dy]]
                if {$what eq {click}} {
                    catch {exec python3 $RK $::env(DISPLAY) run m:$dx,$dy w:300 b:1}
                    settle 1500
                    check "G2345-N5 A REAL CLICK ON A DEVICE OF THE MAIN WINDOW'S SHEET WHILE THE NEW WINDOW IS THE CURRENT ONE, the pointer never having left the main window: the click acts in the main window, which is the current one after it, and the device is selected there (before: the new window is there, the current window, the keyboard, the widget at the device's place; after: the current window; the main sheet's devices and what is selected)" \
                        [list $pre [xschem get current_win_path] [sheet .drw]] [list {1 .x1.drw .x1.drw .drw} .drw {{R1 R5} R5}]
                } else {
                    # the key `w` goes to the new window, which has the keyboard; the clicks
                    # are made on empty sheet of the main window
                    set ey [expr {[winfo rooty .drw] + [winfo height .drw] - 14}]
                    catch {exec python3 $RK $::env(DISPLAY) run k:w w:400 m:[expr {$dx - 60}],$ey w:300 b:1 w:300 m:[expr {$dx + 20}],$ey w:300 b:1}
                    settle 1500
                    set cur [xschem get current_win_path]
                    catch {xschem new_schematic switch .x1.drw {} 0}
                    set nw [list [xschem get wires] [xschem get modified]]
                    catch {xschem callback .x1.drw 2 300 300 65307 0 0 0} ; catch {xschem set_modify 0}
                    catch {xschem new_schematic switch .drw {} 0}
                    set mw [list [xschem get wires] [xschem get modified]]
                    check "G2345-N6 THE KEY `w` TYPED WHILE THE NEW WINDOW HAS THE KEYBOARD, THEN TWO REAL CLICKS ON THE MAIN WINDOW'S SHEET: the clicks act in the main window; no wire is laid in the new window's sheet and it is not marked modified (before: the new window is there, the current window, the keyboard, the widget at the device's place; after: the current window; the new sheet's wires and modified mark; the main sheet's)" \
                        [list $pre $cur $nw $mw] [list {1 .x1.drw .x1.drw .drw} .drw {0 0} {0 0}]
                }
                if {[winfo exists .x1.drw]} { close_second .x1.drw }
                catch {xschem new_schematic switch .drw {} 0} ; catch {xschem unselect_all} ; catch {xschem set_modify 0}
                home
            }
            # A WHEEL NOTCH OVER THE OLDER WINDOW WHILE THE NEW ONE IS THE CURRENT ONE. A window
            # manager that takes a click to give the keyboard leaves the wheel alone: this
            # press arrives with no Enter before it under a window manager too.
            wfile [file join $::USER_CONF_DIR geometry] $places
            arm
            catch {xschem new_schematic switch .drw {} 0} ; catch {xschem unselect_all} ; catch {update}
            set z0 [xschem get zoom]
            park ; ptr_at $RX $RY
            for {set i 0} {$i < 120 && [under] ne {.drw}} {incr i} { catch {update} ; after 25 }
            set kb [kbd .drw] ; catch {update}
            catch {exec python3 $RK $::env(DISPLAY) run k:Control_L+n}
            for {set i 0} {$i < 160 && ![winfo exists .x1.drw]} {incr i} { catch {update} ; after 25 }
            settle 2500
            set pre [list [winfo exists .x1.drw] [xschem get current_win_path] [focus] [under]]
            catch {exec python3 $RK $::env(DISPLAY) run w:200 b:4}
            settle 1500
            set cur [xschem get current_win_path]
            catch {xschem new_schematic switch .drw {} 0}
            check "G2345-N7 ONE REAL WHEEL NOTCH OVER THE MAIN WINDOW'S SHEET WHILE THE NEW WINDOW IS THE CURRENT ONE, the pointer never having left the main window: the notch zooms the main window's sheet, and the main window is the current one after it (before: the new window is there, the current window, the keyboard, the window under the pointer; after: the current window; the main sheet's zoom changed)" \
                [list $pre $cur [expr {[xschem get zoom] != $z0}]] [list {1 .x1.drw .x1.drw .drw} .drw 1]
            if {[winfo exists .x1.drw]} { close_second .x1.drw }
            home
            # A COPY IN HAND IN THE CURRENT WINDOW. The copy goes to another window by the
            # pointer's Enter there, which carries it over; a press in the other window with
            # no Enter before it does not take the current window away from the copy.
            wfile [file join $::USER_CONF_DIR geometry] $places
            arm
            bind .drw <Control-Key-n> {xschem new_schematic create_window {} $::T2 ; break}
            catch {xschem new_schematic switch .drw {} 0} ; catch {xschem unselect_all} ; catch {update}
            set z0 [xschem get zoom]
            park ; ptr_at $RX $RY
            for {set i 0} {$i < 120 && [under] ne {.drw}} {incr i} { catch {update} ; after 25 }
            set kb [kbd .drw] ; catch {update}
            catch {exec python3 $RK $::env(DISPLAY) run k:Control_L+n}
            for {set i 0} {$i < 160 && ![winfo exists .x1.drw]} {incr i} { catch {update} ; after 25 }
            settle 2500
            catch {xschem select instance R2} ; catch {xschem callback .x1.drw 2 300 300 99 0 0 0} ; catch {update}
            set pre [list [winfo exists .x1.drw] [xschem get current_win_path] [expr {([xschem get ui_state] & 64) != 0}] [under]]
            set got {}
            foreach press [expr {$WM eq {} ? {b:4 b:1} : {b:4}}] {
                catch {exec python3 $RK $::env(DISPLAY) run w:200 $press}
                settle 1200
                set cur [xschem get current_win_path]
                if {$cur ne {.x1.drw}} { catch {xschem new_schematic switch .x1.drw {} 0} }
                set held [expr {([xschem get ui_state] & 64) != 0}]
                catch {xschem new_schematic switch .drw {} 0} ; set zc [expr {[xschem get zoom] != $z0}]
                catch {xschem new_schematic switch .x1.drw {} 0}
                lappend got [list $cur $held $zc [lindex [sheet .drw] 0] [lindex [sheet .x1.drw] 0]]
            }
            check "G2345-N8 A COPY IN HAND IN THE NEW WINDOW (a device selected there, the copy begun, not put down), THEN A PRESS IN THE MAIN WINDOW'S SHEET, the pointer never having left it (a wheel notch; with no window manager a click of the left button too): the main window is not made the current one, neither sheet changes, and the copy is still in the new window's hand (before: the new window is there, the current window, a copy in hand there, the window under the pointer; after each press: the current window, the copy still in hand, the main sheet's zoom changed, the main sheet's devices, the new sheet's)" \
                [list $pre $got] [list {1 .x1.drw 1 .drw} [lrepeat [expr {$WM eq {} ? 2 : 1}] {.x1.drw 1 0 {R1 R5} R2}]]
            catch {xschem new_schematic switch .x1.drw {} 0} ; catch {xschem callback .x1.drw 2 300 300 65307 0 0 0} ; catch {xschem unselect_all} ; catch {xschem set_modify 0}
            if {[winfo exists .x1.drw]} { close_second .x1.drw }
            catch {xschem new_schematic switch .drw {} 0} ; catch {xschem unselect_all} ; catch {xschem set_modify 0}
            bind .drw <Control-Key-n> {xschem new_schematic create_window {} {} ; break}
            home
            # a tab taken out of the main window at full screen (the tab menu's command)
            set ::tabbed_interface 1 ; setup_tabbed_interface ; catch {update}
            wfile [file join $::USER_CONF_DIR geometry] $places
            arm
            xschem new_schematic create {} $::T2 ; catch {update} ; settle 1500
            set tab [xschem get current_win_path] ; set ttop [string range $tab 0 end-4]
            catch {xschem fullscreen $tab} ; frame_is . $FS
            park ; ptr_at $RX $RY
            for {set i 0} {$i < 120 && [under] ne {.drw}} {incr i} { catch {update} ; after 25 }
            set kb [kbd .drw] ; catch {update}
            set pre [list [expr {$tab ne {.drw}}] [xschem get current_win_path] $::fullscreen [under] $kb [winfo exists $ttop]]
            catch {xschem new_schematic detach $tab} ; settle 2500
            check "G2345-N4 A TAB TAKEN OUT OF THE MAIN WINDOW AT THE FIRST STEP OF FULL SCREEN, the pointer resting in the main window's sheet: the window it becomes is the current one, has the keyboard and is in front of the main window (before: a tab was made, it is the current one, the frame's step, the window under the pointer, the keyboard in the main sheet, a window of its own; after: its window is there, the current window, the keyboard, the window in front)" \
                [list $pre [list [winfo exists $tab] [xschem get current_win_path] [focus] [lindex [wm stackorder .] end]]] \
                [list [list 1 $tab 1 .drw 1 0] [list 1 $tab $tab $ttop]]
            if {$tab ne {.drw}} { close_second $tab }
            home
            bind .drw <Control-Key-n> $KB0
            set ::USER_CONF_DIR $UCD0
            wm geometry . 640x480+40+60 ; catch {update}
            set ::tabbed_interface $TAB0 ; setup_tabbed_interface ; catch {update}
        }
    }

    # -----------------------------------------------------------------------------------
    # THE TURNS
    group T {
        if {$WM eq {}} {
            puts "skip: G2345-T1 no window manager is live: no window goes to full screen, and none is put under another for the keyboard"
        } else {
            set w [two_windows]
            arm
            # the second window current with the keyboard, the pointer in its sheet; full
            # screen with the bars
            set a [into .x1.drw] ; set kb [kbd .x1.drw]
            catch {xschem fullscreen .x1.drw} ; frame_is .x1 1
            # the pointer where the main window's sheet lies under and the second window's
            # own size does not reach
            ptr_at [expr {[winfo rootx .drw] + [winfo width .drw] / 2}] [expr {[winfo rooty .drw] + [winfo height .drw] / 2}]
            settle 1500
            set pre [list $a $kb [under] [both]]
            set n0 [arm 40]
            catch {xschem fullscreen .x1.drw}
            settle 4000
            set n [expr {$::NSW - $n0}] ; set stopped $::STOPPED
            arm
            check "G2345-T1 (window manager: $WM) A SECOND WINDOW AT FULL SCREEN, THE POINTER WHERE THE MAIN WINDOW'S SHEET LIES UNDER IT AND ITS OWN SIZE DOES NOT REACH, THE STEP TO THE DRAWING AREA ALONE: the windows do not take the keyboard from each other (before the step: the second window current, with the keyboard, the pointer over, both windows; the changes of the current window while the step settles are fewer than 4; the row's own bound did not have to stop them; after: the second window current, at the drawing area alone, the main window with its bars)" \
                [list $pre [expr {$n < 4}] $stopped [both]] \
                [list [list 1 1 .x1.drw [list .x1.drw {0 .menubar 1 0} {1 .x1.menubar 1 1}]] 1 0 [list .x1.drw {0 .menubar 1 0} {2 {} 0 1}]]
            if {$n >= 4} { puts "note: G2345-T1 the current window changed $n times while the step settled (the row's bound stops them at 40)" }
            home
            close_second $w
            set ::tabbed_interface $TAB0 ; setup_tabbed_interface ; catch {update}
        }
    }

    # -----------------------------------------------------------------------------------
    # THE MAIN WINDOW AT FULL SCREEN OVER A WINDOW OF ITS OWN, THE TABS ON
    group V {
        if {$WM eq {}} {
            puts "skip: G2345-V1 G2345-V2 no window manager is live: no window goes to full screen over another"
        } else {
            set ::tabbed_interface 1 ; setup_tabbed_interface ; catch {update}
            wm geometry . 640x480+40+60 ; catch {update}
            # a window of its own beside the tabs, as a Waveforms window is one
            xschem new_schematic create_window {} $::T2 ; catch {update}
            set w [xschem get current_win_path] ; set top [xschem get top_path]
            catch {wm geometry $top 600x420+800+60} ; catch {update} ; settle 1500
            arm
            set a [into .drw] ; set kb [kbd .drw]
            set got {}
            bs .drw ; frame_is . 1 ; lappend got [list [xschem get current_win_path] [one . .drw]]
            # the pointer where the other window lies under and the main window's own size
            # does not reach
            ptr_at [expr {[winfo rootx $top] + [winfo width $top] / 2}] [expr {[winfo rooty $top] + [winfo height $top] / 2}]
            settle 1500
            set at [under]
            set n0 [arm 40]
            bs .drw ; settle 4000 ; lappend got [list [xschem get current_win_path] [one . .drw]]
            set n [expr {$::NSW - $n0}] ; set stopped $::STOPPED
            arm
            bs .drw ; frame_is . 0 ; lappend got [list [one . .drw]]
            check "G2345-V1 (window manager: $WM) THE MAIN WINDOW AT FULL SCREEN OVER A WINDOW OF ITS OWN, THE TABS ON, THE POINTER WHERE THAT WINDOW LIES UNDER AND THE MAIN WINDOW'S OWN SIZE DOES NOT REACH: the second press gives the drawing area alone and the THIRD brings the bars back (a window of its own was made; the main window current with the keyboard; the pointer over the main window's sheet before the second press; after press 1 and 2: the current window, then the main window's `fullscreen`, bar, status bar, frame; after press 3: the same of the main window; the row's bound did not stop anything)" \
                [list [expr {$top ne {}}] $a $kb $at $got $stopped] \
                [list 1 1 1 .drw [list {.drw {1 .menubar 1 1}} {.drw {2 {} 0 1}} {{0 .menubar 1 0}}] 0]
            set got {}
            into .drw
            bs .drw ; frame_is . 1 ; lappend got [one . .drw]
            ptr_at [expr {[winfo rootx $top] + [winfo width $top] / 2}] [expr {[winfo rooty $top] + [winfo height $top] / 2}] ; settle 1000
            bs .drw ; settle 3000 ; lappend got [one . .drw]
            bs .drw ; frame_is . 0 ; lappend got [one . .drw]
            check "G2345-V2 THE FOURTH, FIFTH AND SIXTH PRESS GO ROUND AGAIN: full screen with the bars, the drawing area alone, and the bars back at the sixth (the main window's `fullscreen`, bar, status bar, frame after each)" \
                $got [list {1 .menubar 1 1} {2 {} 0 1} {0 .menubar 1 0}]
            catch {xschem new_schematic switch .drw {} 0}
            for {set k 0} {$k < 3 && $::fullscreen != 0} {incr k} { catch {xschem fullscreen} ; settle 1500 }
            close_second $w
            set ::tabbed_interface $TAB0 ; setup_tabbed_interface ; catch {update}
        }
    }

    # -----------------------------------------------------------------------------------
    # WHAT THE STEP TO THE DRAWING AREA ALONE LEAVES
    group Z {
        park ; arm
        wm geometry . 640x480+40+60 ; catch {update} ; settle 1500
        catch {xschem new_schematic switch .drw {} 0}
        catch {xschem fullscreen} ; frame_is . $FS
        set sw [winfo screenwidth .] ; set sh [winfo screenheight .]
        set ::CONF {}
        bind . <Configure> {+ if {"%W" eq "."} { lappend ::CONF [list %w %h] } }
        catch {xschem fullscreen} ; settle 3000
        set small 0 ; foreach c $::CONF { lassign $c cw ch ; if {$cw < $sw} { incr small } }
        bind . <Configure> {}
        if {$WM eq {}} {
            puts "skip: G2345-Z1 no window manager is live: the window is at no time at full screen"
        } else {
            check "G2345-Z1 (window manager: $WM) ON THE STEP FROM FULL SCREEN WITH THE BARS TO THE DRAWING AREA ALONE THE WINDOW IS NEVER GIVEN A SIZE NARROWER THAN THE SCREEN (the sizes the window was given on that step that are narrower than the screen; the frame at full screen after it)" \
                [list $small [wm attributes . -fullscreen]] [list 0 1]
            if {$small} { puts "note: G2345-Z1 the sizes the main window was given on that step: $::CONF (the screen is ${sw}x$sh)" }
        }
        set z [xschem get zoom] ; set xo [xschem get xorigin] ; set yo [xschem get yorigin]
        set area [list [winfo width .drw] [winfo height .drw] [winfo rootx .drw] [winfo rooty .drw]]
        set st [list $::fullscreen [. cget -menu] [winfo ismapped .statusbar]]
        catch {xschem zoom_full} ; catch {update}
        set same [expr {abs($z - [xschem get zoom]) <= 1e-9 * abs($z) && abs($xo - [xschem get xorigin]) < 1e-6 && abs($yo - [xschem get yorigin]) < 1e-6}]
        puts "say: G2345-Z2 the drawing area after the step: $area of a screen ${sw}x$sh; the count of full zooms still owed to a size event reads [xschem get pending_fullzoom]"
        check "G2345-Z2 AFTER THAT STEP THE DRAWING AREA HAS THE WHOLE WINDOW AND THE SHEET IS AT ITS FULL ZOOM (the state, the bar, the status bar; where a window manager is live the drawing area is the screen; a full zoom given now changes neither the zoom nor the origin)" \
            [list $st [expr {$WM eq {} ? {-} : $area}] $same] \
            [list {2 {} 0} [expr {$WM eq {} ? {-} : [list $sw $sh 0 0]}] 1]
        catch {xschem fullscreen} ; frame_is . 0
    }

    # -----------------------------------------------------------------------------------
    # A TAB AND A WINDOW CLOSED AT THE DRAWING AREA ALONE
    group X {
        park ; arm
        set ::tabbed_interface 1 ; setup_tabbed_interface ; catch {update}
        set t2 {}
        catch { xschem new_schematic create {} $::T2 ; update ; set t2 [xschem get current_win_path] }
        catch {xschem fullscreen} ; frame_is . $FS ; catch {xschem fullscreen} ; settle
        set alone [list [xschem get current_win_path] $::fullscreen [. cget -menu] [winfo ismapped .statusbar]]
        close_second $t2 ; settle 1500
        set stays [list [xschem get current_win_path] $::fullscreen [. cget -menu] [winfo ismapped .statusbar]]
        # the tab that stays takes the main window's state from the tab that closed (issue
        # 2347): it reads the drawing area alone, and ONE step brings the bars back
        set steps 0
        for {set k 0} {$k < 3 && !($::fullscreen == 0 && [. cget -menu] ne {})} {incr k} { catch {xschem fullscreen} ; settle 1500 ; incr steps }
        frame_is . 0
        set back [list $::fullscreen [. cget -menu] [winfo ismapped .statusbar] [wm attributes . -fullscreen]]
        check "G2345-X1 A TAB CLOSED WHILE THE MAIN WINDOW SHOWS THE DRAWING AREA ALONE: the tab that stays shows the drawing area alone, reads that step, and ONE step of `xschem fullscreen` brings its bars and its own size back (a second tab was made; with it in front: the current tab, `fullscreen`, the bar, the status bar; after the close: the current tab, `fullscreen`, the bar, the status bar; the steps it took; after them: `fullscreen`, the bar, the status bar, the frame)" \
            [list [expr {$t2 ni {{} .drw}}] $alone $stays $steps $back] \
            [list 1 [list $t2 2 {} 0] {.drw 2 {} 0} 1 {0 .menubar 1 0}]
        set ::tabbed_interface $TAB0 ; setup_tabbed_interface ; catch {update}
        set w [two_windows]
        park
        catch {xschem fullscreen .x1.drw} ; frame_is .x1 $FS ; catch {xschem fullscreen .x1.drw} ; settle
        set alone [both]
        close_second $w ; settle 1500
        set stays [list [xschem get current_win_path] [winfo exists .x1] [one . .drw]]
        catch {xschem fullscreen} ; frame_is . $FS
        set step [one . .drw]
        for {set k 0} {$k < 3 && $::fullscreen != 0} {incr k} { catch {xschem fullscreen} ; settle 1500 }
        frame_is . 0
        check "G2345-X2 A SECOND WINDOW CLOSED WHILE IT SHOWS THE DRAWING AREA ALONE: the main window stays with its own state and its bars, and its next step is its own first (both windows before the close; after it: the current window, the second window is gone, the main window; after one `xschem fullscreen`; back at its own size)" \
            [list $alone $stays $step [one . .drw]] \
            [list [list .x1.drw {0 .menubar 1 0} [list 2 {} 0 $FS]] {.drw 0 {0 .menubar 1 0}} [list 1 .menubar 1 $FS] {0 .menubar 1 0}]
        set ::tabbed_interface $TAB0 ; setup_tabbed_interface ; catch {update}
    }

    trace remove execution housekeeping_ctx enter swcount
    set ::mouse_follows_focus $MFF0
    foreach b {tk_messageBox ask_save already_open_question} { catch {rename ::$b {}} ; catch {rename ::${b}_g2345 ::$b} }
}

# ---------------------------------------------------------------------------------------
# THE SESSION LOG: a session in a second xschem with the log on, and that log given again in
# a third. Each second xschem runs under `timeout`, on this suite's display, in its own folder.
set LOGGED 0
catch { set LOGGED [expr {[xschem get actionlog_filename] ne {}}] }
proc child {tag log body {from {}}} {
    set dir [file join $::scratch $tag]
    file mkdir $dir
    wfile [file join $dir rc] "set XSCHEM_LIBRARY_DEFS {[file join $::FX library.defs]}\nset library_registry_defs_only 1\nset XSCHEM_LIBRARY_PATH {}\nset no_recent_files 1\nset startup_quiz 0\nset autosave_backup 0\nset tabbed_interface 0"
    set pre [string map [list @DIR@ $dir @T1@ $::T1 @T2@ $::T2 @FROM@ $from] {
set d {@DIR@}
cd $d
set from {@FROM@}
set no_recent_files 1 ; set ::autosave_backup 0
file mkdir [file join $d tmp] ; set ::XSCHEM_TMP_DIR [file join $d tmp]
proc rep {s} { set f [open [file join $::d report.txt] a] ; puts $f $s ; close $f }
catch {rename ::already_open_question {}}
proc ::already_open_question {args} { return cancel }
catch {rename ::tk_messageBox ::tk_messageBox_child}
proc ::tk_messageBox {args} { return ok }
catch {rename ::ask_save ::ask_save_child}
proc ::ask_save {args} { return yes }
set ::formfile {}
catch {rename ::load_file_dialog ::load_file_dialog_child}
proc ::load_file_dialog {args} { return $::formfile }
proc menu_pick {menu label} {
    set last [$menu index end]
    for {set k 0} {$k <= $last} {incr k} {
        if {![catch {$menu entrycget $k -label} l] && $l eq $label} { $menu invoke $k ; update ; return 1 }
    }
    return 0
}
# a line typed in the Command window
proc ciw_type {cmd} {
    if {![winfo exists .ciw.c.e]} { catch {ciw_create} ; update }
    set e .ciw.c.e ; set ::cli_opt_pipe 0
    catch {raise .ciw} ; focus -force $e ; update
    $e delete 1.0 end ; $e insert end $cmd
    set n [llength $::ciw_history]
    event generate $e <KeyPress> -keysym Return ; event generate $e <KeyRelease> -keysym Return ; update
    if {[llength $::ciw_history] == $n} { ciw_exec }
    update
}
# the real pointer where no window of this xschem lies
proc park {} {
    event generate . <Motion> -warp 1 -x [expr {[winfo screenwidth .] - 3 - [winfo rootx .]}] -y [expr {[winfo screenheight .] - 3 - [winfo rooty .]}]
    update ; update
}
# where the session stands: the window in front and every window's sheet with its wires
proc ends {} {
    set front [xschem get current_win_path] ; set o {}
    foreach {w n} [xschem tab_list] {
        xschem new_schematic switch $w
        lappend o "[file tail $n]:[xschem get wires]:$::fullscreen"
    }
    xschem new_schematic switch $front
    return "front $front sheets {$o}"
}
proc leave {} {
    foreach {w n} [xschem tab_list] { catch { xschem new_schematic switch $w ; xschem set_modify 0 } }
    catch { xschem new_schematic switch .drw }
    exit 0
}
catch {wm geometry . 600x420+0+0} ; update
set ::mouse_follows_focus 0
park
xschem load {@T1@}
}]
    wfile [file join $dir child.tcl] "$pre\n$body"
    set cmd [list exec timeout 90 [info nameofexecutable] --pipe -q --rcfile [file join $dir rc]]
    if {$log} { file mkdir [file join $dir logdir] ; lappend cmd --logdir [file join $dir logdir] } else { lappend cmd --nolog }
    lappend cmd --script [file join $dir child.tcl] >& [file join $dir out.txt] < /dev/null
    set st 0
    if {[catch {uplevel #0 $cmd}]} { set st [expr {[lindex $::errorCode 0] eq {CHILDSTATUS} ? [lindex $::errorCode 2] : -1}] }
    set rep {} ; catch {set rep [split [string trim [rbin [file join $dir report.txt]]] \n]}
    return [list $st $rep]
}
# a child's log: its lines of work (the files' folder cut from them)
proc loglines {tag} {
    set o {}
    set lf [lindex [glob -nocomplain -directory [file join $::scratch $tag logdir] *] 0]
    if {$lf eq {}} { return {no log} }
    foreach l [split [rbin $lf] \n] {
        set l [string map [list $::FX/ {}] $l]
        if {$l eq {} || [string index $l 0] eq {#}} continue
        lappend o $l
    }
    return $o
}
group L {
    if {!$GUI || !$LOGGED} {
        puts "skip: G2345-L1 G2345-L2 the session log is off: the rows of the log's lines run with --logdir (on a display)"
    } else {
        # the session: a second sheet in a window of its own by File > `Open in new window`,
        # a wire typed in the main window, `xschem fullscreen .x1.drw` typed three times (the
        # second window goes round and is back at its own size), a wire typed after it
        set SESSION {
set ::formfile {@T2@} ; menu_pick .menubar.file {Open in new window} ; set ::formfile {} ; update
park
xschem new_schematic switch .drw ; update
ciw_type {xschem wire 100 100 200 100}
ciw_type {xschem fullscreen .x1.drw}
ciw_type {xschem fullscreen .x1.drw}
ciw_type {xschem fullscreen .x1.drw}
ciw_type {xschem wire 300 300 400 300}
update
rep "session [ends]"
leave
}
        set r [child sess 1 [string map [list @T2@ $T2] $SESSION]]
        set end {front .x1.drw sheets {tb.sch:1:0 t2.sch:1:0}}
        check "G2345-L1 THE SESSION, WITH SEPARATE WINDOWS AND THE LOG ON: a wire typed in the main window, `xschem fullscreen .x1.drw` typed three times, a wire typed after it: the second wire is the second window's, which the command made current, and the log holds that window's own line before the first line carried out there, the command's own (status; where the session stands: the window in front, each sheet with its wires and its `fullscreen`; the log's lines)" \
            [list [lindex $r 0] [lindex [lindex $r 1] end] [loglines sess]] \
            [list 0 "session $end" [list {xschem load_new_window {t2.sch}} {xschem new_schematic switch .drw tb.sch} {xschem wire 100 100 200 100} {xschem new_schematic switch .x1.drw t2.sch} {xschem fullscreen .x1.drw} {xschem fullscreen .x1.drw} {xschem fullscreen .x1.drw} {xschem wire 300 300 400 300}]]
        set lf [lindex [glob -nocomplain -directory [file join $scratch sess logdir] *] 0]
        set r2 [child again 0 "set r \[replay_action_log_run \$from\]\nupdate\nrep \"door \$r \[ends\]\"\nleave" $lf]
        check "G2345-L2 THAT LOG GIVEN AGAIN IN A FRESH XSCHEM ENDS AS THE SESSION DID (status; the door's answer and where the replay stands)" \
            [list [lindex $r2 0] [lindex [lindex $r2 1] end]] [list 0 "door 1 $end"]
    }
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
