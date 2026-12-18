# test_fullscreen_state_belongs_to_frame_2347.tcl -- issue 2347: the full-screen step and the
# bars a step took off belong to a frame. The main window's are shared by its tabs; a window of
# its own has its own; none is handed from one frame to another.
#
# Run:  tests/headless/run_suites.sh test_fullscreen_state_belongs_to_frame_2347
#       (the display arm; with --nogui every row is a `skip:`; AUDIT_WM=none: no frame goes to
#       full screen, the states and the bars step as with a window manager)
#
# What a designer saw (doc/claude/issues/2347-*.md). Three things say how a window stands:
# the step (`fullscreen`, kept per context), the bars the step took off (xctx->menu_removed)
# and the toolbar (`toolbar_visible`). They were handed from whatever context was left to the
# tab gone to, copied from the first tab to a new one, and left as they stood for a window or
# a tab that was made or closed: a main window that showed its drawing area alone read step 0
# with its bars off after a visit to another window and wanted three presses of the key for
# its bars; a window made then read step 2 with its bars on and no toolbar.
#
# Rows (tabs on; by commands unless said):
#   G2347-T1  the main window at the drawing area alone, a visit to a window of its own and
#             back: it reads its own step, ONE step brings the bars back
#   G2347-T2  two tabs share the main window's state (as before)
#   G2347-T3  a window of its own at full screen with its bars; the main window made
#             current reads its own step 0
#   G2347-T4  a tab closed at the drawing area alone: the tab that stays reads that step, ONE
#             step brings the bars back
#   G2347-T5  a window made while the main window shows the drawing area alone: its bars,
#             its toolbar, step 0, a place of its own; its first step is full screen
#   G2347-T6  from a window of its own straight to a tab that was not in front
#   G2347-T7  a third window made from a window of its own that shows its drawing area alone
#   G2347-T8  a tab detached while the main window shows the drawing area alone
#   G2347-T9  a tab made from a tab that is not the first, at the drawing area alone
#   G2347-N1  the frame left as it is, real pointer: two presses in the main window, a visit
#             of the pointer to the second window and back, the THIRD press brings the bars back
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
    # whatever the group left: the frames given back, every window at its own step, every
    # second window closed, the main window's own sheet loaded again
    if {$::GUI} { catch {cleanup} }
}
set no_recent_files 1
set ::autosave_backup 0
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set scratch [test_scratch fullscreen_state_belongs_to_frame_2347]
catch {test_sim_registry_isolate}
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set FX [file join $scratch files] ; file mkdir $FX
set T1 [file join $FX tb.sch] ; set T2 [file join $FX t2.sch]
wfile $T1 "$head\nC {devices/res} 200 0 0 0 {name=R1 value=1k}\nC {devices/res} 400 100 0 0 {name=R5 value=5k}"
wfile $T2 "$head\nC {devices/res} 200 0 0 0 {name=R2 value=2k}\nC {devices/res} 400 100 0 0 {name=R7 value=7k}"
set T3 [file join $FX t3.sch] ; set T4 [file join $FX t4.sch] ; set T5 [file join $FX t5.sch]
wfile $T3 "$head\nC {devices/res} 200 0 0 0 {name=R3 value=3k}"
wfile $T4 "$head\nC {devices/res} 200 0 0 0 {name=R4 value=4k}"
wfile $T5 "$head\nC {devices/res} 200 0 0 0 {name=R6 value=6k}"
wfile [file join $FX library.defs] "DEFINE devices [file join $repo xschem_libs_newsym devices]"
set ::XSCHEM_LIBRARY_DEFS [file join $FX library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}

set ALL {G2347-T1 G2347-T2 G2347-T3 G2347-T4 G2347-T5 G2347-T6 G2347-T7 G2347-T8 G2347-T9 G2347-T10 G2347-T11 G2347-T12 G2347-G1 G2347-N1}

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
# a window's frame at full screen (1) or not (0), waited for with a bound
proc frame_is {top want} {
    for {set i 0} {$i < 120 && [wm attributes $top -fullscreen] != $want} {incr i} { catch {update} ; after 25 }
    settle
}
# a window's own `fullscreen`: the variable where the window is the current one, else its record
proc fsof {c} {
    if {[xschem get current_win_path] eq $c} { return $::fullscreen }
    if {[info exists ::tctx::${c}(fullscreen)]} { return [set ::tctx::${c}(fullscreen)] }
    return -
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
# the current window is $c, waited for with a bound: 1, or the window that is current
proc cur_is {c} {
    for {set i 0} {$i < 120 && [xschem get current_win_path] ne $c} {incr i} { catch {update} ; after 25 }
    return [expr {[xschem get current_win_path] eq $c ? 1 : [xschem get current_win_path]}]
}
# the real pointer into canvas $c at $x,$y of its own pixels (the server's own Enter; from
# another place first: a pointer that already rests there makes no Enter)
proc into {c {x {}} {y {}}} {
    catch {raise [winfo toplevel $c]} ; catch {update}
    if {$x eq {}} { set x [expr {[winfo width $c] / 2}] ; set y [expr {[winfo height $c] / 2}] }
    # until the server says the pointer rests there (a window that was just mapped again
    # reports its place late), with a bound
    for {set k 0} {$k < 20} {incr k} {
        park
        ptr_at [expr {[winfo rootx $c] + $x}] [expr {[winfo rooty $c] + $y}]
        if {[under] eq $c} break
        after 100 ; catch {update}
    }
    if {[under] ne $c} {
        set top [winfo toplevel $c]
        return "the pointer is over {[under]} at [winfo pointerx .],[winfo pointery .]; $c [winfo width $c]x[winfo height $c] at [winfo rootx $c],[winfo rooty $c] viewable [winfo viewable $c]; $top [wm geometry $top] state [wm state $top] override [wm overrideredirect $top]"
    }
    return [cur_is $c]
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
# a key through the engine's own key entry, as the binding of canvas $c calls it
proc key {c k} { catch {xschem callback $c 2 300 300 $k 0 0 0} ; catch {update} }
proc bs {c} { key $c 92 }
set K_DEL 65535 ; set K_U 117
# a click of the left button at $x,$y of canvas $c, as its bindings call the engine
proc click {c x y} {
    catch {focus $c}
    catch {xschem callback $c 4 $x $y 0 1 0 0} ; catch {xschem callback $c 5 $x $y 0 1 0 256} ; catch {update}
}
# of the CURRENT window's sheet: the middle of device $name in the canvas's own pixels
proc place {name} {
    if {![regexp {Instance: (\S+) (\S+) (\S+) (\S+)} [xschem instance_bbox $name] -> a b d e]} { return {0 0} }
    set z [xschem get zoom]
    return [list [expr {int((($a + $d) / 2.0 + [xschem get xorigin]) / $z)}] [expr {int((($b + $e) / 2.0 + [xschem get yorigin]) / $z)}]]
}
# of the CURRENT window's sheet: the devices by name, and what is selected by name
proc names {} {
    set o {}
    for {set i 0} {$i < [xschem get instances]} {incr i} { lappend o [xschem getprop instance $i name] }
    return [lsort $o]
}
proc picked {} { set o {} ; foreach n [xschem selected_set] { lappend o $n } ; return [lsort $o] }
# the same of window $c, read there and the current window put back
proc sheet {c} {
    set cur [xschem get current_win_path]
    if {$cur ne $c} { catch {xschem new_schematic switch $c {} 0} }
    set r [list [names] [picked]]
    if {$cur ne $c} { catch {xschem new_schematic switch $cur {} 0} }
    return $r
}
# of the CURRENT window: does its context draw for the size its canvas has, and is the sheet
# at the full zoom of that size ({1 1}). The zoom is taken as full within a twentieth: a bar
# that wraps after the size event the zoom was given at moves the drawing area by a few rows
# (::FITS keeps each ratio for the suite's `say:` line).
proc fit {} {
    set cv [expr {[xschem get top_path] eq {} ? {.drw} : [xschem get current_win_path]}]
    set bw ? ; regexp {xrect\[0\].width=(\d+)} [xschem globals] -> bw
    set z [xschem get zoom] ; xschem zoom_full ; catch {update}
    set zf [xschem get zoom] ; lappend ::FITS [format %.4f [expr {$z / $zf}]]
    return [list [expr {$bw == [winfo width $cv]}] [expr {abs($z - $zf) < 0.05 * $zf}]]
}
set ::FITS {}
# the same of window $c, read there (a switch by command that draws nothing) and put back
proc fitof {c} {
    set cur [xschem get current_win_path]
    if {$cur ne $c} { catch {xschem new_schematic switch $c {} 0} }
    set r [fit]
    if {$cur ne $c} { catch {xschem new_schematic switch $cur {} 0} }
    return $r
}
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
# two windows side by side: the second window's canvas ({} where none came). The pointer is
# parked first: a window that maps under it, or moves away from under it, makes an Enter.
set G_MAIN 640x480+40+60 ; set G_SECOND 600x420+700+60
proc two_windows {tabs} {
    park
    set ::tabbed_interface $tabs ; setup_tabbed_interface
    wm geometry . $::G_MAIN ; catch {update}
    if {$tabs} { xschem new_schematic create_window {} $::T2 } else { xschem new_schematic create {} $::T2 }
    catch {update}
    set w [xschem get current_win_path]
    if {$w eq {.drw} || [xschem get top_path] eq {}} { return {} }
    wm geometry [xschem get top_path] $::G_SECOND ; catch {update}
    settle 1500
    xschem zoom_full ; catch {update}
    catch {xschem new_schematic switch .drw {} 0} ; xschem zoom_full ; xschem unselect_all ; catch {update}
    return $w
}
# the second window closed unasked, the main window current
proc close_second {w} {
    catch {xschem set semaphore 0}
    catch { xschem new_schematic switch $w {} 0 ; xschem set_modify 0 ; xschem new_schematic destroy $w {} 0 }
    catch {xschem new_schematic switch .drw {} 0} ; catch {xschem set_modify 0} ; catch {update}
}
proc cleanup {} {
    catch {xschem set semaphore 0}
    catch {free_frames}
    catch {home}
    foreach c {.x1.drw .x2.drw .x3.drw .x4.drw .x5.drw .x6.drw} {
        if {[winfo exists $c] || [array exists ::tctx::$c]} { catch {close_second $c} }
    }
    catch {xschem new_schematic switch .drw {} 0}
    catch {xschem unselect_all} ; catch {xschem set_modify 0}
    catch {xschem load $::T1} ; catch {update} ; catch {xschem zoom_full} ; catch {update}
    catch {xschem set_modify 0}
}
# THE FRAME LEFT AS IT IS. With no window manager no frame goes to full screen. Under one the
# two windows are taken out of its hands for these rows (override-redirect: it gives them no
# frame and answers no request about them), which is what a window manager that does not put
# a window at full screen does with the key's request. frames_held says 1 where one step of
# the main window then changed no frame; the main window is back at its own step either way.
proc hold_frames {} {
    if {$::WM eq {}} return
    remap 1
}
# both windows taken down, given to or taken from the window manager, and put up again at
# their places; waited for until both are on the screen (the window manager's own unmap of a
# window it was managing can arrive after the window was mapped again), with a bound
proc remap {ov} {
    set tops {}
    foreach {top g} [list . $::G_MAIN .x1 $::G_SECOND] {
        if {![winfo exists $top] || [wm overrideredirect $top] == $ov} continue
        lappend tops $top $g ; wm withdraw $top
    }
    catch {update} ; after 200 ; catch {update}
    foreach {top g} $tops { wm overrideredirect $top $ov ; wm geometry $top $g ; wm deiconify $top ; raise $top }
    for {set k 0} {$k < 60} {incr k} {
        catch {update} ; set up 1
        foreach {top g} $tops { if {![winfo viewable $top]} { set up 0 ; catch {wm deiconify $top} } }
        if {$up} break
        after 50
    }
    settle 1200
}
proc free_frames {} {
    if {$::WM eq {}} return
    remap 0
}
proc frames_held {} {
    if {$::WM eq {}} { return 1 }
    set g0 [list [winfo width .] [winfo height .]]
    catch {xschem new_schematic switch .drw {} 0}
    catch {xschem fullscreen .drw} ; settle 1500
    set held [expr {![wm attributes . -fullscreen] && [list [winfo width .] [winfo height .]] eq $g0}]
    for {set k 0} {$k < 3 && $::fullscreen != 0} {incr k} { catch {xschem fullscreen .drw} ; settle 1500 }
    return $held
}

# of the window $top (its context $c): its step, a menu bar on it, its status bar and its
# toolbar on the screen, its frame at full screen
proc st {top c} {
    set p [expr {$top eq {.} ? {} : $top}]
    return [list [fsof $c] [expr {[$top cget -menu] ne {}}] [winfo ismapped $p.statusbar] \
        [expr {[winfo exists $p.toolbar] && [winfo ismapped $p.toolbar]}] [wm attributes $top -fullscreen]]
}
# $n steps of window (or tab) $c by the command; it is the current one afterwards
proc fs {c n} { for {set i 0} {$i < $n} {incr i} { catch {xschem fullscreen $c} ; settle 1500 } }
# the steps the main window takes until it reads step 0 with its bars on (9: not after five)
proc presses {} {
    for {set k 0} {$k < 5} {incr k} {
        if {$::fullscreen == 0 && [. cget -menu] ne {} && [winfo ismapped .statusbar]} { return $k }
        catch {xschem fullscreen [xschem get current_win_path]} ; settle 1500
    }
    return 9
}
proc sw {c} { catch {xschem new_schematic switch $c} ; settle 600 }

if {!$GUI} {
    puts "skip: $ALL there is no display: no window has a frame, a bar or a pointer (they run on the display arm and with --logdir)"
} else {
    set WM [wmname]
    set FS [expr {$WM ne {} ? 1 : 0}]   ;# a frame at full screen reads 1 only where a window manager is live
    set MFF0 $::mouse_follows_focus
    set TAB0 $::tabbed_interface
    puts "say: the screen is [winfo screenwidth .]x[winfo screenheight .]; the window manager live is {$WM}; mouse_follows_focus $MFF0, tabbed_interface $TAB0, toolbar_visible $::toolbar_visible"
    foreach b {tk_messageBox ask_save already_open_question} { if {[llength [info commands ::$b]]} { rename ::$b ::${b}_g2347 } }
    proc ::tk_messageBox {args} { return ok }
    proc ::ask_save {args} { return yes }
    proc ::already_open_question {args} { return ok }
    set ::mouse_follows_focus 1
    xschem load $T1 ; catch {update} ; xschem zoom_full ; catch {update}
    catch {wm deiconify .} ; catch {raise .} ; catch {update}
    # the toolbar on: a frame that is made is to have it, a step takes it off and puts it back
    if {!$::toolbar_visible} { catch {toolbar_show {}} ; catch {update} }
    set ON [list 0 1 1 1 0]                 ;# step 0, its bars and its toolbar on, its own size
    set ALONE [list 2 0 0 0 $FS]            ;# the drawing area alone

    group T {
        park
        set ::tabbed_interface 1 ; setup_tabbed_interface
        wm geometry . $::G_MAIN ; catch {update}
        xschem new_schematic create_window {} $::T2 ; catch {update}
        set W [xschem get current_win_path] ; set WT [xschem get top_path]
        if {$WT eq {}} { error "no window of its own came" }
        wm geometry $WT $::G_SECOND ; catch {update} ; settle 1500
        sw .drw
        set start [list [st . .drw] [st $WT $W]]

        # T1: a visit to the window of its own and back
        fs .drw 2 ; set a [st . .drw]
        sw $W ; set v [xschem get current_win_path] ; sw .drw
        set b [st . .drw] ; set k [presses]
        check "G2347-T1 THE MAIN WINDOW AT THE DRAWING AREA ALONE, A VISIT TO A WINDOW OF ITS OWN AND BACK: the main window reads its own step and its bars are off as they were; ONE step brings the bars back (both windows at the start; the main window at the drawing area alone; the window visited; the main window after the visit; the steps to its bars; the main window then)" \
            [list $start $a $v $b $k [st . .drw]] [list [list $ON $ON] $ALONE $W $ALONE 1 $ON]

        # T3: the window of its own at full screen with its bars, the main window made current
        fs $W 1 ; set a [st $WT $W]
        sw .drw ; set b [st . .drw]
        fs $W 2 ; set c [st $WT $W]
        sw .drw
        check "G2347-T3 A WINDOW OF ITS OWN AT FULL SCREEN WITH ITS BARS, THE MAIN WINDOW MADE CURRENT: the main window reads its own step 0 (the window of its own after one step; the main window made current; the window of its own after two steps more; the main window)" \
            [list $a $b $c [st . .drw]] [list [list 1 1 1 1 $FS] $ON $ON $ON]

        # T2: two tabs share the main window's state
        xschem new_schematic create {} $::T3 ; catch {update} ; settle 800
        set TAB [xschem get current_win_path]
        fs $TAB 2 ; set a [st . $TAB]
        sw .drw ; set b [st . .drw] ; set k [presses]
        sw $TAB ; set c [st . $TAB]
        check "G2347-T2 TWO TABS SHARE THE MAIN WINDOW'S STATE, as before: the second tab in front at the drawing area alone; the first tab brought in front reads the same; one step brings the bars back; the second tab in front again reads step 0 with the bars on (a second tab came; it at the drawing area alone; the first tab in front; the steps; the second tab in front again)" \
            [list [expr {$TAB ni [list {} .drw $W]}] $a $b $k $c] [list 1 $ALONE $ALONE 1 $ON]

        # T6: from the window of its own straight to the tab that is not in front
        fs $TAB 2
        sw $W ; sw .drw
        set b [st . .drw] ; set k [presses]
        check "G2347-T6 FROM A WINDOW OF ITS OWN STRAIGHT TO A TAB THAT WAS NOT IN FRONT, the main window at the drawing area alone: the tab reads that step with the bars off; ONE step brings the bars back (the tab gone to; the steps; the main window then)" \
            [list $b $k [st . .drw]] [list $ALONE 1 $ON]

        # T9: a tab made from a tab that is not the first, at the drawing area alone
        sw $TAB ; fs $TAB 2
        xschem new_schematic create {} $::T4 ; catch {update} ; settle 800
        set NT [xschem get current_win_path]
        set b [st . $NT] ; set k [presses]
        check "G2347-T9 A TAB MADE FROM A TAB THAT IS NOT THE FIRST, the main window at the drawing area alone: the new tab reads that step with the bars off; ONE step brings the bars back (a third tab came; it; the steps; the main window then)" \
            [list [expr {$NT ni [list {} .drw $W $TAB]}] $b $k [st . $NT]] [list 1 $ALONE 1 $ON]

        # T8: a tab detached while the main window shows the drawing area alone (the third tab
        # in front, the second one detached behind it)
        fs $NT 2
        catch {xschem new_schematic detach $TAB} ; catch {update} ; settle 1500
        set DT [winfo toplevel $TAB]
        set a [list [expr {$DT ne {.}}] [xschem get current_win_path] [st . $NT]]
        set d [st $DT $TAB]
        fs $TAB 1 ; set d1 [st $DT $TAB] ; fs $TAB 2
        sw $NT ; set k [presses]
        check "G2347-T8 A TAB DETACHED WHILE THE MAIN WINDOW SHOWS THE DRAWING AREA ALONE: the detached tab is a window with its bars and its toolbar that reads step 0, its first step is full screen with its bars; the main window keeps its step and takes ONE step to its bars (it is a window of its own, the current context, the main window; the detached window; after its first step; the main window's steps to its bars; the main window then)" \
            [list $a $d $d1 $k [st . $NT]] [list [list 1 $NT $ALONE] $ON [list 1 1 1 1 $FS] 1 $ON]

        # T4: a tab closed at the drawing area alone
        fs $NT 2
        catch {xschem set_modify 0} ; catch {xschem new_schematic destroy $NT} ; catch {update} ; settle 1000
        set stays [xschem get current_win_path]
        set b [st . $stays] ; set k [presses]
        check "G2347-T4 A TAB CLOSED AT THE DRAWING AREA ALONE: the tab that stays reads that step with the bars off; ONE step brings the bars back (the tab is gone; the tab that stays; the steps; the main window then)" \
            [list [expr {$stays ne $NT}] $b $k [st . $stays]] [list 1 $ALONE 1 $ON]

        # T5: a window made while the main window shows the drawing area alone
        sw .drw ; fs .drw 2
        set ::SG {}
        proc ::sg_enter {args} { lappend ::SG $::fullscreen }
        trace add execution set_geom enter ::sg_enter
        xschem new_schematic create_window {} $::T4 ; catch {update}
        trace remove execution set_geom enter ::sg_enter
        set W2 [xschem get current_win_path] ; set W2T [xschem get top_path] ; settle 1500
        set a [st $W2T $W2]
        fs $W2 1 ; set a1 [st $W2T $W2] ; fs $W2 2
        sw .drw ; set c [st . .drw] ; set k [presses]
        check "G2347-T5 A WINDOW MADE WHILE THE MAIN WINDOW SHOWS THE DRAWING AREA ALONE: it has its bars and its toolbar and reads step 0, its place was set as for a window at its own size, and its first step is full screen with its bars; the main window keeps its step and takes ONE step to its bars (the new window; the step its place was set at; after its first step; the main window; its steps to its bars)" \
            [list $a $::SG $a1 $c $k] [list $ON 0 [list 1 1 1 1 $FS] $ALONE 1]

        # T7: a third window made from a window of its own that shows its drawing area alone
        fs $W2 2 ; set a [st $W2T $W2]
        xschem new_schematic create_window {} $::T5 ; catch {update}
        set W3 [xschem get current_win_path] ; set W3T [xschem get top_path] ; settle 1500
        set b [st $W3T $W3]
        fs $W2 1 ; set c [st $W2T $W2]
        check "G2347-T7 A WINDOW MADE FROM A WINDOW OF ITS OWN THAT SHOWS ITS DRAWING AREA ALONE: the new one has its bars and its toolbar and reads step 0; the window it was made from keeps its step and takes one step to its bars (that window at the drawing area alone; the new window; that window after one step)" \
            [list $a $b $c] [list $ALONE $ON $ON]
    }

    # -----------------------------------------------------------------------------------
    # A TAB DETACHED WHILE IT IS THE ONE IN FRONT (it is the current context then): the new
    # window begins as a window does, the main window keeps the step it showed
    group D {
        park
        set ::tabbed_interface 1 ; setup_tabbed_interface
        wm geometry . $::G_MAIN ; catch {update}
        sw .drw
        set got {}
        foreach n {1 2} t [list $::T3 $::T4] {
            xschem new_schematic create {} $t ; catch {update} ; settle 800
            set TAB [xschem get current_win_path]
            fs $TAB $n ; set m0 [st . $TAB]
            catch {xschem new_schematic detach $TAB} ; catch {update} ; settle 1500
            set DT [winfo toplevel $TAB]
            set d [st $DT $TAB] ; set m [st . .drw]
            fs $TAB 1 ; set d1 [st $DT $TAB] ; fs $TAB 2
            sw .drw ; set k [presses]
            lappend got [list [expr {$DT ne {.}}] $m0 $d $m $d1 $k [st . .drw]]
            close_second $TAB
        }
        set S1 [list 1 1 1 1 $FS]
        check "G2347-T10 A TAB DETACHED WHILE IT IS THE ONE IN FRONT, the main window at full screen with its bars, and then at the drawing area alone: the detached tab is a window with its bars and its toolbar that reads step 0 and its first step is full screen with its bars; the main window, which shows the first tab then, keeps the step it had and takes two steps, and one, to its own size with its bars (each time: it is a window of its own; the main window before; the detached window; the main window behind it; the detached window after one step; the steps the main window takes; the main window then)" \
            $got [list [list 1 $S1 $ON $S1 $S1 2 $ON] [list 1 $ALONE $ON $ALONE $S1 1 $ON]]
    }

    # -----------------------------------------------------------------------------------
    # THE TAB IN FRONT DETACHED WHILE A WINDOW OF ITS OWN IS THE CURRENT ONE: the main
    # frame's state is in that tab's saved record then, and it goes to the tab the main window
    # shows next; the window that is current keeps its own
    group E {
        park
        set ::tabbed_interface 1 ; setup_tabbed_interface
        wm geometry . $::G_MAIN ; catch {update}
        sw .drw
        set got {}
        foreach n {1 2} t [list $::T3 $::T4] {
            xschem new_schematic create {} $t ; catch {update} ; settle 800
            set TAB [xschem get current_win_path]
            fs $TAB $n ; set m0 [st . $TAB]
            xschem new_schematic create_window {} $::T5 ; catch {update} ; settle 1000
            set W [xschem get current_win_path] ; set WT [winfo toplevel $W]
            catch {xschem new_schematic detach $TAB} ; catch {update} ; settle 1500
            set DT [winfo toplevel $TAB]
            set d [st $DT $TAB] ; set wst [list [xschem get current_win_path] [st $WT $W]]
            sw .drw ; set m [st . .drw] ; set k [presses]
            lappend got [list [expr {$DT ne {.} && $WT ne {.} && $W ne $TAB}] $m0 $d [expr {$wst eq [list $W $ON]}] $m $k [st . .drw]]
            close_second $TAB ; close_second $W
        }
        set S1 [list 1 1 1 1 $FS]
        check "G2347-T12 THE TAB IN FRONT DETACHED WHILE A WINDOW OF ITS OWN IS THE CURRENT ONE, the main window at full screen with its bars, and then at the drawing area alone: the detached tab is a window with its bars that reads step 0, the window of its own stays the current one at step 0 with its bars, and the main window, once its sheet is current again, reads the step it had and takes two steps, and one, to its own size with its bars (each time: two windows of their own; the main window before; the detached window; the current window as it was; the main window when its sheet is current again; the steps it takes; the main window then)" \
            $got [list [list 1 $S1 $ON 1 $S1 2 $ON] [list 1 $ALONE $ON 1 $ALONE 1 $ON]]
    }

    # -----------------------------------------------------------------------------------
    # A WINDOW MADE WHILE THE MAIN WINDOW SHOWS THE DRAWING AREA ALONE HAS NO BAR TAKEN OFF:
    # its toolbar switched off in it stays off through its own three steps
    group M {
        park
        set ::tabbed_interface 1 ; setup_tabbed_interface
        wm geometry . $::G_MAIN ; catch {update}
        sw .drw
        if {!$::toolbar_visible} { catch {toolbar_show {}} ; catch {update} }
        fs .drw 2
        xschem new_schematic create_window {} $::T5 ; catch {update}
        set B [xschem get current_win_path] ; set BT [xschem get top_path] ; settle 1500
        set a [st $BT $B]
        catch {toolbar_hide $BT} ; set ::toolbar_visible 0 ; catch {update} ; settle 400
        set b [st $BT $B]
        set tb {}
        foreach k {1 2 3} { fs $B 1 ; lappend tb [lindex [st $BT $B] 3] }
        check "G2347-T11 A WINDOW MADE WHILE THE MAIN WINDOW SHOWS THE DRAWING AREA ALONE, ITS TOOLBAR THEN SWITCHED OFF IN IT: the toolbar stays off through that window's three steps (it was not taken off by a step, so no step puts it back) (the new window; with its toolbar switched off; its toolbar after each of its three steps)" \
            [list $a $b $tb] [list $ON {0 1 1 0 0} {0 0 0}]
        close_second $B
        sw .drw ; if {!$::toolbar_visible} { catch {toolbar_show {}} ; catch {update} }
    }

    # -----------------------------------------------------------------------------------
    # THE PLACE REMEMBERED FOR THE NEXT SESSION IS THE WINDOW'S OWN, also where the session
    # ends at a step: what the end of a session saves (store_geom), read back from the file
    # the next start reads (a scratch folder stands in for the user's)
    group G {
        park
        set ::tabbed_interface 0 ; setup_tabbed_interface
        wm geometry . $::G_MAIN ; catch {update} ; settle 1000
        sw .drw
        set UCD $::USER_CONF_DIR
        set ::USER_CONF_DIR [file join $::FX conf] ; file mkdir $::USER_CONF_DIR
        proc gline {key} {
            set r {}
            catch {
                set f [open [file join $::USER_CONF_DIR geometry]] ; set d [read $f] ; close $f
                foreach l [split $d \n] { if {[llength $l] >= 2 && [lindex $l 0] eq $key} { set r [lindex $l 1] } }
            }
            return $r
        }
        set key [xschem get current_name]
        set got {}
        set rc [catch {
            store_geom . $key ; set g0 [gline $key]
            fs .drw 1 ; store_geom . $key ; set g1 [gline $key]
            fs .drw 1 ; store_geom . $key ; set g2 [gline $key]
            fs .drw 1 ; store_geom . $key ; set g3 [gline $key]
        } e]
        set ::USER_CONF_DIR $UCD
        if {$rc} { error $e }
        puts "say: G2347-G1 the place saved at the window's own size $g0; at full screen with the bars $g1; at the drawing area alone $g2; back at its own size $g3"
        check "G2347-G1 A SESSION THAT ENDS AT A STEP REMEMBERS THE WINDOW'S OWN PLACE, NOT THE SCREEN'S: the place saved at full screen with the bars and at the drawing area alone is the one saved at the window's own size (the size saved at the window's own size; the place saved at each of the two steps is that one)" \
            [list [lindex [split $g0 +] 0] [expr {$g1 eq $g0}] [expr {$g2 eq $g0}]] [list [lindex [split $::G_MAIN +] 0] 1 1]
    }

    # -----------------------------------------------------------------------------------
    # THE FRAME LEFT AS IT IS, a real pointer: the bars are back at the third press after a
    # visit of the pointer to another window
    group N {
        set w [two_windows 1]
        hold_frames
        if {$w eq {} || ![frames_held]} {
            puts "skip: G2347-N1 the window manager live ($WM) put a frame at full screen that was taken out of its hands, or no second window came ($w): this row runs where the frame is left as it is (AUDIT_WM=none)"
        } else {
            set a [into .drw] ; set kb [kbd .drw]
            bs .drw ; settle 1000 ; bs .drw ; settle 1000
            set two [st . .drw]
            set v [into $w] ; set b [into .drw] ; kbd .drw
            set back [st . .drw]
            bs .drw ; settle 1000
            check "G2347-N1 THE FRAME LEFT AS IT IS, TWO PRESSES OF `\\` IN THE MAIN WINDOW, THE POINTER INTO THE SECOND WINDOW'S SHEET AND BACK, THE THIRD PRESS: the bars of the main window are back at the third press (the pointer made the main window current, the keyboard in it; after two presses; the pointer made the second window current, then the main window again; the main window after the visit; after the third press)" \
                [list $a $kb $two [list $v $b] $back [st . .drw]] [list 1 1 {2 0 0 0 0} {1 1} {2 0 0 0 0} $ON]
        }
    }
    set ::mouse_follows_focus $MFF0
    set ::tabbed_interface $TAB0 ; catch {setup_tabbed_interface}
    foreach b {tk_messageBox ask_save already_open_question} {
        catch {rename ::$b {}}
        if {[llength [info commands ::${b}_g2347]]} { rename ::${b}_g2347 ::$b }
    }
    catch {xschem set_modify 0}
}

if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
