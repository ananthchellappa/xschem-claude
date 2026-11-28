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
#         still holds the edit (what the same close made in that window leaves, measured on the base)
#     T3  the other window is clean, the main window has unsaved changes; the stand-in would answer
#         Cancel: nothing is asked, the clean window goes, the main window keeps its edit and its ~
#     T4  the same with the stand-in answering OK: nothing is asked either
#     T5  the other window has a keyboard 'm' move still live; Cancel: one prompt; the window stays,
#         modified, the gesture over, its ~ holding what the screen shows; a per-window setting the
#         drag's end resets (constr_mv) reads reset when that window is entered again
#     T6  the same, OK: one prompt; the window goes; the cell file is untouched and the ~ holds the
#         moved shapes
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
    puts "skip: T0-T6 (tabbed interface off and on), U1, U1c, U2, U3, X1-X6, N1, N2, M1-M3 -- a window's close\
          button, its prompt, its menus and a live drag need a display; this suite runs on the display arm"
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

## the rc the user runs with: fluid editing, the keyboard 'm' move, the autosaved ~ backup
set launch_library_manager 0
source [file join $REPO sky130A cadence_style_rc]
catch {destroy .libmgr}
fixture_paths
## a crash-recovery offer can never block a load here
proc ::xschem_recover_backup {args} { return 0 }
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
    foreach f [list $::TBB $::BGB] { file delete -force $f }
    file copy -force [file join $::SRCL bandgap schematic bandgap.sch] $::BG
    file copy -force [file join $::SRCL tb_bandgap schematic tb_bandgap.sch] $::TB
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
# T -- issue 1720's table, the tabbed interface off and on
# ================================================================================================
foreach {tb tname} {0 off 1 on} {
band T.$tname {
    ## T0: what the button runs
    reset_all; tabbed $tb
    set k [second]
    check "T0.$tname the close script of a separate window names that window, with the tabbed\
           interface $tname (window made: [winfo exists $k])" \
        [string trim [wm protocol [winfo toplevel $k] WM_DELETE_WINDOW]] "xschem new_schematic destroy $k {}"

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
            set want [list {} [list 1 [list bandgap.sch $top $k]] 0 {.drw tb_bandgap.sch 0 0} $BG_MD5 \
                [list $BG_P0 [expr {$BG_W0 + 1}]]]
            set says "ONE prompt, naming the other window's cell, on that window; OK: the window goes, the\
                main window is current and clean, the cell file is untouched and the ~ still holds the edit"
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
            set want [list {} [list 1 [list bandgap.sch $top $k]] 0 {.drw tb_bandgap.sch 0 0} $BG_MD5 \
                [list $plive $BG_W0]]
            set says "ONE prompt, naming that window's cell, on that window; OK: the window goes, the cell file\
                is untouched and the ~ holds the moved shapes; the main window is current and clean"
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

rename ::tk_messageBox {}; rename ::cow_real_mb ::tk_messageBox

# `OVERALL: ok` is the completion sentinel tests/banner_rule.tcl's banner_complete requires;
# `RESULT:` stays LAST because summarize_all publishes a case's last RESULT line.
if {$fail == 0} { puts "OVERALL: ok ($npass checks)"
                  puts "RESULT: ALL PASS ($npass checks)" } \
else            { puts "RESULT: $fail FAILED ($npass passed)" }
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
