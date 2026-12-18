# test_fullscreen_step_leaves_no_guard_2351.tcl -- issue 2351: a full-screen step does not
# keep its window the current one, and a key or a click acts on the sheet under the pointer.
#
# Run:  tests/headless/run_suites.sh test_fullscreen_step_leaves_no_guard_2351
#       (the display arm; with --nogui every row is a `skip:`)
#       AUDIT_WM=none tests/headless/run_suites.sh test_fullscreen_step_leaves_no_guard_2351
#       (no window manager: no frame goes to full screen, group B is a `skip:`)
#
# What a designer saw (doc/claude/issues/2351-*.md). The three steps of the full-screen key
# set the count of a window that is being opened, and while that count stands no other window
# is made current. A size event spends it. Where the frame is left as it is (a window manager
# that does not put a window at full screen; none at all) the first step is followed by no
# size event: the window stayed current whatever the pointer and the keyboard did, and the
# Delete key typed in a second window deleted what was selected in the FIRST window's sheet.
# Where the frame does change, the window that shrank back to its own size stayed current
# while the pointer rested on another window's sheet. And the key typed in a window that is
# not current (issue 2345) left that window current under a pointer that rests in another
# sheet: a click there was dropped, or picked in the sheet of the window typed in.
#
# Rows:
#   G2351-N*  the frame left as it is: one press in the first window, the pointer and the
#             keyboard in a second window: the second is current, the Delete key and a click
#             act there, the first sheet keeps every device; `u` puts back what was deleted
#   G2351-P*  the key typed in a window that is not current while the pointer rests in the
#             current window's sheet, the frame left as it is: the window under the pointer
#             is current again, a click picks there
#   G2351-B*  a window manager: the step back to the window's own size while the pointer rests
#             where another window's sheet shows then: that window is current, and the window
#             that shrank draws for its own size at its full zoom
#   G2351-O*  what the guard is for: a window that is being opened stays current through an
#             Enter of another window
#   G2351-Z*  the full zoom after each step's change of size
#
# Under a window manager the two windows are taken out of its hands for groups N and P (see
# hold_frames); the rows say so where a frame goes to full screen all the same.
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
set scratch [test_scratch fullscreen_step_leaves_no_guard_2351]
catch {test_sim_registry_isolate}
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set FX [file join $scratch files] ; file mkdir $FX
set T1 [file join $FX tb.sch] ; set T2 [file join $FX t2.sch]
wfile $T1 "$head\nC {devices/res} 200 0 0 0 {name=R1 value=1k}\nC {devices/res} 400 100 0 0 {name=R5 value=5k}"
wfile $T2 "$head\nC {devices/res} 200 0 0 0 {name=R2 value=2k}\nC {devices/res} 400 100 0 0 {name=R7 value=7k}"
wfile [file join $FX library.defs] "DEFINE devices [file join $repo xschem_libs_newsym devices]"
set ::XSCHEM_LIBRARY_DEFS [file join $FX library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}

set ALL {G2351-N1 G2351-N2 G2351-N3 G2351-N4 G2351-P1 G2351-P2 G2351-P3 G2351-B1 G2351-B2 G2351-B3 G2351-B4 G2351-O1 G2351-O2 G2351-S1 G2351-Z1}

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
    foreach c {.x1.drw .x2.drw .x3.drw .x4.drw} {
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

if {!$GUI} {
    puts "skip: $ALL there is no display: no window has a frame or a pointer (they run on the display arm and with --logdir)"
} else {
    set WM [wmname]
    set MFF0 $::mouse_follows_focus
    set TAB0 $::tabbed_interface
    puts "say: the screen is [winfo screenwidth .]x[winfo screenheight .]; the window manager live is {$WM}; mouse_follows_focus $MFF0, tabbed_interface $TAB0"
    foreach b {tk_messageBox ask_save already_open_question} { if {[llength [info commands ::$b]]} { rename ::$b ::${b}_g2351 } }
    proc ::tk_messageBox {args} { return ok }
    proc ::ask_save {args} { return yes }
    proc ::already_open_question {args} { return ok }
    set ::mouse_follows_focus 1
    xschem load $T1 ; catch {update} ; xschem zoom_full ; catch {update}
    catch {wm deiconify .} ; catch {raise .} ; catch {update}

    # -----------------------------------------------------------------------------------
    # WHAT THE GUARD IS FOR: a window that is being opened stays the current one
    group O {
        park
        set ::tabbed_interface 0 ; setup_tabbed_interface
        set ::OSEEN {}
        # in the middle of the making of the window (as its place is set) the main window's
        # canvas sends an Enter, as the pointer resting there does when the new window maps
        proc ::o_enter {args} {
            catch {xschem callback .drw 7 20 20 0 0 0 0}
            lappend ::OSEEN [xschem get current_win_path] [xschem get pending_fullzoom]
        }
        trace add execution set_geom enter ::o_enter
        xschem new_schematic create {} $::T2 ; catch {update}
        trace remove execution set_geom enter ::o_enter
        set w [xschem get current_win_path] ; set f [file tail [xschem get schname]]
        settle 1500
        set after [list [xschem get pending_fullzoom]]
        catch {xschem new_schematic switch .drw {} 0} ; lappend after [file tail [xschem get schname]]
        check "G2351-O1 WHAT THE GUARD IS FOR: A WINDOW THAT IS BEING OPENED STAYS CURRENT. A second window is made by command; in the middle of its making the main window's canvas sends an Enter: the new window stays the current one there (its count of a window being opened reads 1), it is current when the command comes back and shows its own sheet; afterwards the count reads 0 and the main window shows its own sheet (seen in the middle; current after; its sheet; the count and the main window's sheet after)" \
            [list $::OSEEN $w $f $after] [list {.x1.drw 1} .x1.drw t2.sch {0 tb.sch}]
        close_second .x1.drw
    }

    # -----------------------------------------------------------------------------------
    # THE KEY TYPED WHILE A WINDOW IS BEING OPENED. The door that leaves the new window's
    # count standing after its own work (a schematic opened in a new window, the tabs off:
    # newwin_defer_fullzoom, whose timer or the window's first size event spends it), and
    # `\` in the new window before anything else is served, the pointer resting in the
    # first window's sheet. The count must be spent all the same.
    if {$WM ne {}} {
        puts "skip: G2351-O2 a window manager is live ($WM): the new window's frame sends a size event that spends its count (this row runs where no frame sends one: AUDIT_WM=none)"
    } else {
        group O2 {
            park
            set ::tabbed_interface 0 ; setup_tabbed_interface
            # the first window in the screen's lower right corner, the pointer near that
            # corner of its sheet: a new window does not come up there
            wm geometry . 640x480+[expr {[winfo screenwidth .] - 660}]+[expr {[winfo screenheight .] - 520}] ; catch {update} ; settle 800
            catch {xschem new_schematic switch .drw {} 0} ; xschem unselect_all ; xschem select instance R1 ; catch {update}
            set a [into .drw [expr {[winfo width .drw] - 60}] [expr {[winfo height .drw] - 50}]] ; set kb [kbd .drw]
            xschem new_schematic create {} $::T2
            set w [xschem get current_win_path]
            newwin_defer_fullzoom $w
            set at [list $w [xschem get pending_fullzoom] [under]]
            catch {xschem callback $w 2 300 300 92 0 0 0}
            settle 4000
            # the new window's count, four seconds later; a device selected in its sheet
            catch {xschem new_schematic switch $w {} 0}
            set mark [xschem get pending_fullzoom]
            xschem unselect_all ; xschem select instance R2 ; catch {update}
            # the pointer and the keyboard back in the first window, the Delete key typed there
            set b [into .drw [expr {[winfo width .drw] - 60}] [expr {[winfo height .drw] - 50}]] ; set kb2 [kbd .drw]
            key .drw $::K_DEL
            set del [list [lindex [sheet .drw] 0] [lindex [sheet $w] 0]]
            puts "say: G2351-O2 the new window came up at [wm geometry [winfo toplevel $w]]; the first window is at [wm geometry .]"
            check "G2351-O2 THE KEY `\\` TYPED IN A WINDOW THAT IS BEING OPENED, THE POINTER RESTING IN THE FIRST WINDOW'S SHEET: the new window's count of a window being opened is spent all the same, and the Delete key typed in the first window afterwards deletes the device selected in the FIRST window's sheet, not the new window's (the pointer made the first window current, the keyboard in it; at the key: the new window current, its count, the window under the pointer; four seconds later: the new window's count; the pointer back in the first window made it current, the keyboard in it; the first sheet's devices and the new window's after the Delete key)" \
                [list $a $kb $at $mark $b $kb2 $del] [list 1 1 [list $w 1 .drw] 0 1 1 [list R5 {R2 R7}]]
            catch {xschem new_schematic switch $w {} 0 ; xschem set pending_fullzoom 0}
            catch {xschem new_schematic switch .drw {} 0 ; xschem set pending_fullzoom 0}
        }
    }

    # -----------------------------------------------------------------------------------
    # THE FRAME LEFT AS IT IS: one press, then the pointer and the keyboard in another window
    foreach tabs {0 1} {
        group N$tabs {
            set w [two_windows $tabs]
            hold_frames
            if {$w eq {} || ![frames_held]} {
                puts "skip: [expr {$tabs ? {G2351-N4} : {G2351-N1 G2351-N2 G2351-N3}}] the window manager live ($WM) put a frame at full screen that was taken out of its hands, or no second window came ($w): these rows run where the frame is left as it is (AUDIT_WM=none)"
            } else {
                # a device of the main sheet selected, the pointer and the keyboard in the main window
                catch {xschem new_schematic switch .drw {} 0} ; xschem unselect_all ; xschem select instance R1 ; catch {update}
                set a [into .drw] ; set kb [kbd .drw]
                set pre [list $a $kb [picked]]
                bs .drw ; settle 1200
                set one [list [fsof .drw] [. cget -menu] [wm attributes . -fullscreen] [xschem get current_win_path]]
                # the pointer and the keyboard into the second window's sheet
                set a2 [into $w] ; set kb2 [kbd $w]
                set cur [xschem get current_win_path]
                key $w $::K_DEL
                set del [list [xschem get current_win_path] [sheet .drw] [sheet $w]]
                if {!$tabs} {
                    check "G2351-N1 THE FRAME LEFT AS IT IS, ONE PRESS OF `\\` IN THE MAIN WINDOW (a device of its sheet selected), THEN THE POINTER AND THE KEYBOARD IN THE SECOND WINDOW'S SHEET: the second window is the current one (before the press: the pointer made the main window current, the keyboard in it, what is selected; after the press: the main window's step, its bar, its frame, the current window; then: the pointer made the second window current, the keyboard in it, the current window)" \
                        [list $pre $one [list $a2 $kb2 $cur]] \
                        [list {1 1 R1} {1 .menubar 0 .drw} [list 1 1 $w]]
                    check "G2351-N2 THE DELETE KEY TYPED THERE DELETES NOTHING OF THE MAIN WINDOW'S SHEET: it has every device it had and the one that was selected (the current window; the main sheet's devices and what is selected there; the second sheet's)" \
                        $del [list $w {{R1 R5} R1} {{R2 R7} {}}]
                    # a click on a device of the second sheet picks it there; the Delete key
                    # deletes it there; `u` puts it back there
                    catch {xschem new_schematic switch $w {} 0}
                    lassign [place R2] px py
                    ptr_at [expr {[winfo rootx $w] + $px}] [expr {[winfo rooty $w] + $py}]
                    click $w $px $py
                    set got [list [xschem get current_win_path] [sheet $w] [lindex [sheet .drw] 1]]
                    key $w $::K_DEL ; lappend got [sheet $w] [lindex [sheet .drw] 0]
                    key $w $::K_U ; lappend got [xschem get current_win_path] [lindex [sheet $w] 0] [lindex [sheet .drw] 0]
                    check "G2351-N3 A CLICK ON A DEVICE OF THE SECOND SHEET PICKS IT THERE, THE DELETE KEY DELETES IT THERE, `u` PUTS IT BACK THERE, and the main sheet is as it was all along (after the click: the current window, the second sheet's devices and what is selected, what is selected in the main sheet; after the Delete key: the second sheet, the main sheet's devices; after `u`: the current window, the second sheet's devices, the main sheet's)" \
                        $got [list $w {{R2 R7} R2} R1 {R7 {}} {R1 R5} $w {R2 R7} {R1 R5}]
                } else {
                    check "G2351-N4 THE SAME WITH THE TABS ON (the second window a window of its own): after one press in the main window the pointer and the keyboard make the second window current, and the Delete key typed there deletes nothing of the main sheet (before; after the press; the second window made current; after the Delete key: the current window, the main sheet, the second sheet)" \
                        [list $pre $one [list $a2 $kb2 $cur] $del] \
                        [list {1 1 R1} {1 .menubar 0 .drw} [list 1 1 $w] [list $w {{R1 R5} R1} {{R2 R7} {}}]]
                }
            }
            free_frames ; home
            if {$w ne {}} { close_second $w }
        }
    }

    # -----------------------------------------------------------------------------------
    # THE KEY TYPED IN A WINDOW THAT IS NOT CURRENT WHILE THE POINTER RESTS IN THE CURRENT
    # WINDOW'S SHEET, the frame left as it is: the pointer decides again
    foreach tabs {1 0} {
        group P$tabs {
            set w [two_windows $tabs]
            hold_frames
            if {$w eq {} || ![frames_held]} {
                puts "skip: [expr {$tabs ? {G2351-P1 G2351-P2} : {G2351-P3}}] the window manager live ($WM) put a frame at full screen that was taken out of its hands, or no second window came ($w): these rows run where the frame is left as it is (AUDIT_WM=none)"
            } else {
                catch {xschem new_schematic switch .drw {} 0} ; xschem unselect_all ; catch {update}
                lassign [place R1] px py
                # the pointer on the device R1 of the main sheet, the keyboard in the second window
                set a [into .drw $px $py] ; set kb [kbd $w] ; catch {update}
                set pre [list $a $kb [under] [xschem get current_win_path]]
                puts "say: G2351-P the tabs $tabs: the device R1 lies at $px,$py of a drawing area [winfo width .drw]x[winfo height .drw] at [winfo rootx .drw],[winfo rooty .drw] of the screen; the pointer is at [winfo pointerx .],[winfo pointery .], over {[under]}; viewable [winfo viewable .drw]"
                bs $w ; settle 1200
                set got [list [fsof $w] [xschem get current_win_path] [under] [focus]]
                # a click where the pointer rests; it has not moved
                click .drw $px $py
                set clk [list [xschem get current_win_path] [sheet .drw] [sheet $w]]
                if {$tabs} {
                    check "G2351-P1 THE KEY `\\` TYPED IN THE SECOND WINDOW WHILE THE POINTER RESTS ON A DEVICE OF THE MAIN SHEET (the tabs on, the frame left as it is): the second window takes its step up, and the main window, under the pointer, is the current one again; the keyboard stays in the second window, where the key was typed, so that the next press walks that window on (it goes with the pointer at the step back: row G2345-K6 of test_fullscreen_own_window_2345) (before: the pointer made the main window current, the keyboard in the second, the window under the pointer, the current window; after: the second window's step, the current window, the window under the pointer, the keyboard)" \
                        [list $pre $got] [list {1 1 .drw .drw} [list 1 .drw .drw $w]]
                    check "G2351-P2 A CLICK WHERE THE POINTER RESTS PICKS THE DEVICE OF THE MAIN SHEET and nothing of the second sheet (the current window; the main sheet's devices and what is selected; the second sheet's)" \
                        $clk [list .drw {{R1 R5} R1} {{R2 R7} {}}]
                } else {
                    # one key further: the Delete key through the canvas the click gave the keyboard to
                    key .drw $::K_DEL ; set d [list [sheet .drw] [lindex [sheet $w] 0]]
                    key .drw $::K_U ; lappend d [lindex [sheet .drw] 0] [lindex [sheet $w] 0]
                    check "G2351-P3 THE SAME WITH THE TABS OFF, AND ONE KEY FURTHER: the click picks the device of the main sheet, the Delete key deletes it there and `u` puts it back there; the second sheet is as it was (before; after the key; after the click: the current window, the main sheet, the second sheet; after the Delete key: the main sheet, the second sheet's devices; after `u`: the main sheet's devices, the second sheet's)" \
                        [list $pre $got $clk $d] \
                        [list {1 1 .drw .drw} [list 1 .drw .drw $w] [list .drw {{R1 R5} R1} {{R2 R7} {}}] [list {R5 {}} {R2 R7} {R1 R5} {R2 R7}]]
                }
            }
            free_frames ; home
            if {$w ne {}} { close_second $w }
        }
    }

    # -----------------------------------------------------------------------------------
    # A WINDOW MANAGER: the step back to the window's own size
    if {$WM eq {}} {
        puts "skip: G2351-B1 G2351-B2 G2351-B3 G2351-B4 G2351-S1 G2351-Z1 no window manager is live: no frame goes to full screen and none comes back (they run under one; AUDIT_WM=openbox)"
    } else {
        foreach tabs {0 1} {
            group B$tabs {
                set w [two_windows $tabs]
                if {$w eq {}} { error "no second window came" }
                # a device selected in each sheet
                catch {xschem new_schematic switch $w {} 0} ; xschem unselect_all ; xschem select instance R2 ; catch {update}
                catch {xschem new_schematic switch .drw {} 0} ; xschem unselect_all ; xschem select instance R1 ; catch {update}
                # where the second window's sheet shows once the main window is back at its own size
                set sx [expr {[winfo rootx $w] + [winfo width $w] / 2}] ; set sy [expr {[winfo rooty $w] + [winfo height $w] / 2}]
                set a [into .drw] ; set kb [kbd .drw]
                bs .drw ; frame_is . 1
                set s1 [list [fsof .drw] [wm attributes . -fullscreen]]
                ptr_at $sx $sy ; settle 600
                set over1 [under]
                bs .drw ; settle
                bs .drw ; frame_is . 0
                set c [cur_is $w] ; settle 800
                set kf [focus]
                # one key further, through the canvas that has the keyboard, and `u` after it
                if {[string match {*drw} $kf]} { key $kf $::K_DEL }
                set del [list $kf [lindex [sheet .drw] 0] [lindex [sheet $w] 0]]
                if {[string match {*drw} $kf]} { key $kf $::K_U }
                lappend del [lindex [sheet .drw] 0] [lindex [sheet $w] 0]
                if {!$tabs} {
                    check "G2351-B1 UNDER A WINDOW MANAGER ($WM), THE MAIN WINDOW (a device of its sheet selected) TO FULL SCREEN, TO THE DRAWING AREA ALONE AND BACK while the pointer rests where the second window's sheet shows then: the second window is the current one after the step back and has the keyboard (before: the pointer made the main window current, the keyboard in it; the first step: its state, its frame at full screen; the window under the pointer then; after the step back: the second window current, the main window's step, its frame, the window under the pointer, the widget that has the keyboard)" \
                        [list $a $kb $s1 $over1 [list $c [fsof .drw] [wm attributes . -fullscreen] [under] $kf]] \
                        [list 1 1 {1 1} .drw [list 1 0 0 $w $w]]
                    check "G2351-B2 ONE KEY FURTHER, A DEVICE SELECTED IN EACH SHEET: the Delete key typed then goes to the second window, which has the keyboard, and deletes the device selected in ITS sheet; the main sheet keeps every device; `u` typed there puts it back (the widget the key was typed in; after the Delete key: the main sheet's devices, the second sheet's; after `u`: the same two)" \
                        $del [list $w {R1 R5} R7 {R1 R5} {R2 R7}]
                    check "G2351-B3 THE WINDOW THAT SHRANK BACK DRAWS FOR ITS OWN SIZE AT ITS FULL ZOOM, though its size event came when another window was current (the context draws for the canvas's size; the sheet is at its full zoom)" \
                        [fitof .drw] {1 1}
                } else {
                    check "G2351-B4 THE SAME WITH THE TABS ON (the second window a window of its own): the second window is current after the step back and has the keyboard, the Delete key typed there deletes the device selected in its sheet and `u` puts it back, the main sheet keeps every device, the main window draws for its own size at its full zoom (before; the first step; under the pointer then; after the step back, with the widget that has the keyboard; the widget the keys were typed in and the two sheets' devices after each; the main window's fit)" \
                        [list $a $kb $s1 $over1 [list $c [fsof .drw] [wm attributes . -fullscreen] [under] $kf] $del [fitof .drw]] \
                        [list 1 1 {1 1} .drw [list 1 0 0 $w $w] [list $w {R1 R5} R7 {R1 R5} {R2 R7}] {1 1}]
                }
                home
                close_second $w
            }
        }
        # the window that shrank back is drawn with its own settings: the main window with
        # its grid on, the second with its grid off. What the drawing reads is watched (a
        # read trace on the setting): every read made while the main window's context is the
        # one drawn must find the main window's own value.
        group S {
            set w [two_windows 0]
            if {$w eq {}} { error "no second window came" }
            set G0 $::draw_grid
            catch {xschem new_schematic switch $w {} 0} ; set ::draw_grid 0 ; xschem redraw ; catch {update}
            catch {xschem new_schematic switch .drw {} 0} ; set ::draw_grid 1 ; xschem redraw ; catch {update}
            set sx [expr {[winfo rootx $w] + [winfo width $w] / 2}] ; set sy [expr {[winfo rooty $w] + [winfo height $w] / 2}]
            set a [into .drw] ; set kb [kbd .drw]
            bs .drw ; frame_is . 1
            ptr_at $sx $sy ; settle 600
            bs .drw ; settle
            set ::GR {}
            proc ::g_read {args} { lappend ::GR [list [xschem get current_win_path] $::draw_grid] }
            trace add variable ::draw_grid read ::g_read
            bs .drw ; frame_is . 0
            set c [cur_is $w] ; settle 800
            trace remove variable ::draw_grid read ::g_read
            set seen {}
            foreach r $::GR { if {[lindex $r 0] eq {.drw}} { lappend seen [lindex $r 1] } }
            set own {}
            foreach c2 [list .drw $w] { catch {xschem new_schematic switch $c2 {} 0} ; lappend own $::draw_grid }
            check "G2351-S1 THE WINDOW THAT SHRANK BACK IS DRAWN WITH ITS OWN SETTINGS, the main window's grid on and the second window's off: every read of the grid setting made while the main window's sheet is drawn finds it on, though the second window is the current one by then; each window keeps its own setting (before: the pointer made the main window current, the keyboard in it; the second window current after the step back; the values read for the main window's sheet during the step back; the two windows' own settings afterwards)" \
                [list $a $kb $c [lsort -unique $seen] $own] [list 1 1 1 1 {1 0}]
            foreach c2 [list .drw $w] { catch {xschem new_schematic switch $c2 {} 0} ; set ::draw_grid $G0 }
            home
            close_second $w
        }
        # the full zoom after each step's change of size, in the window that is current
        group Z {
            park
            set ::tabbed_interface 0 ; setup_tabbed_interface
            wm geometry . $::G_MAIN ; catch {update} ; settle 1000
            catch {xschem new_schematic switch .drw {} 0} ; xschem zoom_full ; catch {update}
            set a [into .drw] ; kbd .drw
            set got {}
            # zoomed in first: a step that owed no zoom would leave this view
            xschem zoom_in ; xschem zoom_in ; catch {update}
            bs .drw ; frame_is . 1 ; lappend got [list [fsof .drw] [wm attributes . -fullscreen] [fit]]
            xschem zoom_in ; xschem zoom_in ; catch {update}
            bs .drw ; settle ; lappend got [list [fsof .drw] [wm attributes . -fullscreen] [fit]]
            xschem zoom_in ; xschem zoom_in ; catch {update}
            bs .drw ; frame_is . 0 ; lappend got [list [fsof .drw] [wm attributes . -fullscreen] [fit]]
            puts "say: G2351-Z1 the zoom after each of the three steps, as a part of the full zoom of the size the window has then: [lrange $::FITS end-2 end]"
            check "G2351-Z1 THE FULL ZOOM AFTER EACH STEP'S CHANGE OF SIZE: the sheet zoomed in before each of the three steps of one window; after each the context draws for the canvas's size and the sheet is at the full zoom of that size, within a twentieth (per step: the state, the frame at full screen, the fit)" \
                $got [list {1 1 {1 1}} {2 1 {1 1}} {0 0 {1 1}}]
            home
        }
    }
    set ::mouse_follows_focus $MFF0
    set ::tabbed_interface $TAB0 ; catch {setup_tabbed_interface}
    foreach b {tk_messageBox ask_save already_open_question} {
        catch {rename ::$b {}}
        if {[llength [info commands ::${b}_g2351]]} { rename ::${b}_g2351 ::$b }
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
