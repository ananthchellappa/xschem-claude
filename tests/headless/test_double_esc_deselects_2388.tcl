# test_double_esc_deselects_2388.tcl -- issue 2388: a quick double press of Escape lets the
# whole selection go (the setting `double_escape_deselects_ms`, 0 as shipped = off).
#
# Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_double_esc_deselects_2388
#
# What a designer asked for (doc/claude/issues/2388-*.md): Escape pressed twice quickly
# deselects everything; one Escape alone stays what it was; a key held down is no double press.
#
# Rows (the suite's letter Q and the issue's number):
#   Q2388-T*  the rule with the times GIVEN (the last word of `xschem callback`, as the canvas's
#             own bindings hand the X server's time on): within the time, further apart, the
#             setting 0, a key held down (the server's release and press at one time), no
#             release between, a key with no time, a third press, the time's wrap,
#             `escape_deselects` on; a key held, let go and pressed again (two taps make a
#             double press; a key the server repeated is no tap, and a repeat is never "the
#             press before", also where it is the first press a sheet sees). Every arm.
#   Q2388-U*  something under way at the second press: a move, a copy, a wire begun, a mouse
#             button held, a busy window, the wire command that rests. Each ends as the same
#             presses end with the setting 0. U5 is of another kind: a symbol taken in hand lets
#             the selection go by itself, and the row shows the second press does no more than
#             Escape did. Every arm.
#   Q2388-B*  what the canvas's bindings hand on (a display).
#   Q2388-W*  two windows, and two tabs of one window: a press in each (a display). A key acts
#             on the window it is typed in unless the real pointer rests in the canvas of the
#             window that is current (issue 1720), so W1 and W2 put the pointer first and say
#             which window each press acted on. W4, W5: a held key's repeats carried into the
#             second window, the second tab.
#   Q2388-K*  REAL keys, made by the X server (a display that is an Xvfb of this machine, with
#             XTEST): 150 ms apart, further apart, held down, the setting 0, a move and a copy
#             begun between the two, held then let go and pressed again (also with a setting
#             longer than the hold, and with the real pointer carried into a second window
#             while the key is held). Each row says the times the canvas was handed; a row
#             whose key did not reach the canvas says so and skips.
#   Q2388-L*  the session log (--logdir): the one line, and the log given again in this xschem
#             and in a fresh one with no display.
#   Q2388-D*  the setting as shipped; Escape's lines of the key list and of the manual's copy.
#
# Seen red on the code before: doc/claude/left_1915_batch/receipts/R15-B5q-fix.md.

set PL_SUITE [file normalize [info script]]
source [file join [file dirname [info script]] press_lines_2249.tcl]
source [file join [file dirname [info script]] scratch.tcl]
set suite_name double_esc_deselects_2388
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] in_hand_keys_2005.tcl]

# The window's own size, before the first sheet: the places below are worked out from the zoom
# that zoom_full gives, and a test home that other suites used hands on the last window's size.
if {$GUI} {
    wm geometry . {}
    set h0 -1
    for {set i 0} {$i < 40 && [winfo height .] != $h0} {incr i} { set h0 [winfo height .] ; update ; after 60 ; update }
}
set ::autosave_backup 0
# the setting as this xschem came up with it (no key file sourced)
set SHIPPED [expr {[info exists ::double_escape_deselects_ms] ? $::double_escape_deselects_ms : {no such setting}}]
proc seldevs {st} { set o {} ; foreach s [dict get $st sel] { if {[lindex $s 0] eq {inst}} { lappend o [lindex $s 1] } } ; lsort $o }
set ESC 65307

# Escape pressed and let go at a time of the server's, the pointer where it was last
proc P {t {st 0} {w .drw}} { lassign $::PL_LAST mx my ; xschem callback $w 2 $mx $my $::ESC 0 0 $st $t ; update idletasks }
proc R {t {w .drw}} { lassign $::PL_LAST mx my ; xschem callback $w 3 $mx $my $::ESC 0 0 0 $t ; update idletasks }
# two devices and a pin selected, by a script (no line of the log)
proc sel3 {} {
    xschem unselect_all ; xschem select instance [pl_idx R1] ; xschem select instance [pl_idx V1]
    catch {xschem select pin [pl_idx R1] 0}
    pl_hover 275 70
}
set SEL3 {{inst R1} {inst V1} {pin R1 0}}
proc under {} { expr {[xschem get ui_state] & ~8} }
# the bench as saved, a profile, the setting, the three selected. An Escape with no time
# first: it ends the pair a press of the row before could make with this row's first press.
proc q_begin {prof ms} { begin $prof ; pl_key $::ESC ; set ::double_escape_deselects_ms $ms ; sel3 }
# the same steps with the setting on and with it 0: {selection, what is under way, the devices}
proc both {prof steps} {
    set o {}
    foreach ms {400 0} {
        q_begin $prof $ms
        uplevel #0 $steps
        lappend o [list [pl_sel] [under] [pl_devs]]
        catch {xschem abort_operation} ; esc ; esc ; xschem set_modify 0
    }
    return $o
}

# ── the rule, with the times given: every arm ───────────────────────────────────────────
group T {
    q_begin $PL_USER 400
    set a [pl_sel]
    P 1000 ; set b [pl_sel] ; R 1050 ; P 1150 ; R 1200
    check "Q2388-T1 TWO PRESSES OF ESCAPE 150 ms APART, the setting 400, two devices and a pin selected, nothing under way: the first press keeps the selection, the second lets all of it go (selected before; after the first press; after the second)" \
        [list $a $b [pl_sel] [xschem get lastsel]] [list $SEL3 $SEL3 {} 0]
    q_begin $PL_USER 400
    P 1000 ; R 1050 ; P 1700 ; R 1750
    set a [pl_sel]
    q_begin $PL_USER 400
    P 1000 ; R 1050 ; P 1401 ; R 1450
    set b [pl_sel]
    q_begin $PL_USER 400
    P 1000 ; R 1050 ; P 1400 ; R 1450
    check "Q2388-T2 FURTHER APART THAN THE SETTING: the second press 700 ms after the first keeps the selection, and so does one 401 ms after it; one 400 ms after it lets it go" \
        [list $a $b [pl_sel]] [list $SEL3 $SEL3 {}]
    q_begin $PL_USER 0
    P 1000 ; R 1050 ; P 1150 ; R 1200
    set a [pl_sel]
    q_begin $PL_USER 400
    unset ::double_escape_deselects_ms
    set rc [catch { P 1000 ; R 1050 ; P 1150 ; R 1200 } err]
    set b [pl_sel]
    set ::double_escape_deselects_ms 0
    q_begin $PL_USER -5
    P 1000 ; R 1050 ; P 1150 ; R 1200
    check "Q2388-T3 THE SETTING 0 (as shipped): two presses 150 ms apart keep the selection; the same with the variable unset (nothing raised) and with a figure below 0" \
        [list $a $rc $b [pl_sel]] [list $SEL3 0 $SEL3 $SEL3]
    # a key held down, as the server repeats it: the first repeat after its delay, then a
    # release and a press at ONE time every 40 ms, for longer than three times the setting
    q_begin $PL_USER 400
    P 1000
    for {set t 1660} {$t < 2700} {incr t 40} { R $t ; P $t }
    R 2700
    set a [pl_sel]
    q_begin $PL_USER 400
    P 1000
    for {set t 1660} {$t < 2700} {incr t 40} { R $t ; P [expr {$t + 1}] }
    R 2700
    set b [pl_sel]
    q_begin $PL_USER 400
    P 1000
    for {set t 1150} {$t < 2700} {incr t 40} { P $t }
    R 2700
    check "Q2388-T4 A KEY HELD DOWN IS NO DOUBLE PRESS, however long: Escape repeated every 40 ms for 1.7 s as a release and a press at one time keeps the selection; the same where each press is stamped 1 ms after its release; the same for a server that repeats the press with no release between" \
        [list $a $b [pl_sel]] [list $SEL3 $SEL3 $SEL3]
    q_begin $PL_USER 400
    pl_key $::ESC ; pl_key $::ESC
    set a [pl_sel]
    P 1000 ; R 1050 ; pl_key $::ESC ; P 1150
    set b [pl_sel]
    R 1200 ; P 1300
    check "Q2388-T5 A KEY WITH NO TIME IS NEVER PART OF A DOUBLE PRESS (a script's `xschem callback` without the last word): two of them keep the selection; one between two timed presses ends the pair before it, and the timed press after it is a first press; the press 150 ms after that one lets the selection go" \
        [list $a $b [pl_sel]] [list $SEL3 $SEL3 {}]
    q_begin $PL_USER 400
    P 4294967200 ; R 4294967250 ; P 54 ; R 100
    set a [pl_sel]
    q_begin $PL_USER 400
    P -100 ; R -50 ; P 50 ; R 100
    check "Q2388-T6 THE SERVER'S TIME WRAPS (32 bits of milliseconds; the binding prints it as a signed figure): two presses 150 ms apart across the wrap let the selection go, in both spellings" \
        [list $a [pl_sel]] [list {} {}]
    q_begin "$PL_USER ; set ::escape_deselects 1" 400
    P 1000 ; set a [pl_sel] ; R 1050 ; P 1150 ; R 1200
    set ::escape_deselects 0
    check "Q2388-T7 WITH `escape_deselects` ON the first press lets the selection go, as before; the second finds nothing selected (after the first; after the second)" \
        [list $a [pl_sel]] [list {} {}]
    q_begin $PL_USER 400
    P 1000 ; R 1050 ; P 1150 ; R 1200
    sel3
    P 1300 ; R 1350
    set a [pl_sel]
    P 1450 ; R 1500
    check "Q2388-T9 A THIRD QUICK PRESS DOES NOTHING MORE: a double press, then (by a script) the three selected again, then a third press 150 ms after the second: it is a first press and the selection stays; a fourth 150 ms after the third makes a pair with it and lets the selection go (after the third; after the fourth)" \
        [list $a [pl_sel]] [list $SEL3 {}]
    # one key further on: the Delete key and `u` after the double press
    q_begin $PL_USER 400
    P 1000 ; R 1050 ; P 1150 ; R 1200
    set n0 [llength [pl_devs]]
    pl_hover 275 70 ; pl_key 65535
    set a [list [expr {[llength [pl_devs]] == $n0}] [xschem get modified]]
    pl_key 117
    check "Q2388-T8 ONE KEY FURTHER ON: after the double press the Delete key deletes nothing and the sheet is not modified; `u` then changes nothing and selects nothing" \
        [list $a [expr {[llength [pl_devs]] == $n0}] [pl_sel]] [list {1 0} 1 {}]
    xschem set_modify 0
    # A KEY HELD, LET GO AND PRESSED AGAIN. `hold` is the key held from 1000 as a server
    # repeats it: the first repeat `delay` ms later, then one every 40 ms up to `last`.
    proc hold {last {delay 660} {pair 1}} {
        P 1000
        for {set t [expr {1000 + $delay}]} {$t <= $last} {incr t 40} { if {$pair} { R $t } ; P $t }
    }
    q_begin $PL_USER 400
    hold 2660 ; R 2700 ; P 2750
    set a [pl_sel]
    R 2800 ; P 2900 ; R 2950
    set a2 [pl_sel]
    q_begin $PL_USER 400
    hold 3980 ; R 4020 ; P 4320 ; R 4370
    check "Q2388-T10 A KEY HELD, LET GO AND PRESSED AGAIN IS NO DOUBLE PRESS (a key the server repeated is no tap): Escape held for 1.7 s as the server repeats it, let go, pressed 50 ms later: the selection stays, though the last repeat came 90 ms before that press; that press is a first press, and one 150 ms after it lets the selection go; held for 3 s and pressed 300 ms after the let-go: the selection stays (after the press that follows the hold; after the one 150 ms later; the 3 s hold)" \
        [list $a $a2 [pl_sel]] [list $SEL3 {} $SEL3]
    q_begin $PL_USER 400
    P 1000 ; R 2700 ; P 2750 ; R 2800
    set a [pl_sel]
    q_begin $PL_USER 400
    hold 2660 ; R 2700 ; P 3200 ; R 3250
    check "Q2388-T11 THE SAME HAND ON A SERVER THAT DOES NOT REPEAT (a press, the release 1.7 s later, a press 50 ms after it): the selection stays, as on the server that repeats; and a hold as repeated, let go and pressed 500 ms later: the selection stays" \
        [list $a [pl_sel]] [list $SEL3 $SEL3]
    q_begin $PL_USER 400
    P 1000 ; R 1300 ; P 1350 ; R 1400
    check "Q2388-T12 A SHORT HOLD AND A QUICK PRESS ARE A DOUBLE PRESS: Escape held for 300 ms (shorter than the server's repeat delay), let go, pressed 50 ms later, 350 ms after the first press: the selection is let go" \
        [list [pl_sel] [xschem get lastsel]] [list {} 0]
    q_begin $PL_USER 400
    hold 2660 150 0
    set a [pl_sel]
    R 2700 ; P 2750 ; R 2800
    set b [pl_sel]
    P 2900 ; R 2950
    check "Q2388-T13 A SERVER THAT REPEATS WITH PRESSES ALONE (no release until the hand lets go; the first repeat 150 ms after the press): the selection stays through the hold, and stays at the press 50 ms after the let-go; that press is a first press, and one 150 ms after it lets the selection go (after the hold; after the press that follows it; after the one 150 ms later)" \
        [list $a $b [pl_sel]] [list $SEL3 $SEL3 {}]
    q_begin $PL_USER 400
    hold 1650 250
    set a [pl_sel]
    q_begin $PL_USER 400
    hold 1250 250 ; R 1300 ; P 1350 ; R 1400
    set b [pl_sel]
    P 1500 ; R 1550
    check "Q2388-T14 A SERVER WHOSE REPEAT DELAY IS SHORTER THAN THE SETTING (250 ms, the setting 400): the repeats of a key held for 650 ms keep the selection, though the first comes within the setting; held for 300 ms WITH ONE REPEAT, let go and pressed 50 ms later, 350 ms after the hand's first press: the selection stays (a key the server repeated is no tap); that press is a first press, and one 150 ms after it lets the selection go (after the 650 ms hold; after the press that follows the short hold; after the one 150 ms later)" \
        [list $a $b [pl_sel]] [list $SEL3 $SEL3 {}]
    # THE REPEATS OF A HELD KEY AS THE FIRST PRESSES A SHEET SEES: the hand's press went
    # elsewhere (to a form of the window that closed on it, to another window), and nothing
    # with a time is noted on this sheet (q_begin's Escape has none)
    q_begin $PL_USER 400
    for {set t 1660} {$t <= 1780} {incr t 40} { R $t ; P $t }
    R 1800 ; P 1830
    set a [pl_sel]
    R 1880 ; P 1980 ; R 2030
    set a2 [pl_sel]
    q_begin $PL_USER 400
    for {set t 1660} {$t <= 1780} {incr t 40} { P $t }
    R 1800 ; P 1830 ; R 1880
    check "Q2388-T15 A HELD KEY'S REPEATS AS THE FIRST PRESSES THE SHEET SEES (the hand's press went elsewhere; no Escape with a time noted here before): four repeats, each a release and a press at one time, the let-go, a press 30 ms later: the selection stays; that press is a first press, and one 150 ms after it lets the selection go; the same four repeats from a server that repeats with presses alone, the let-go, a press 30 ms later: the selection stays (after the press that follows the repeats; after the one 150 ms later; presses alone)" \
        [list $a $a2 [pl_sel]] [list $SEL3 {} $SEL3]
    q_begin $PL_USER 400
    R 1660 ; P 1660 ; R 1700 ; P 1730 ; R 1780
    set a [pl_sel]
    P 1880 ; R 1930
    check "Q2388-T16 ONE REPEAT, FIRST SEEN AS A RELEASE AND A PRESS AT ONE INSTANT with no press noted before it, the let-go 40 ms later, a press 30 ms after that: the selection stays (the release is noted though no press was; the press at its instant is a repeat and never the press before); that press is a first press, and one 150 ms after it lets the selection go (after the press that follows the repeat; after the one 150 ms later)" \
        [list $a [pl_sel]] [list $SEL3 {}]
}

# ── something under way at the second press: every arm ──────────────────────────────────
group U {
    foreach {tag key what bit left} [list U1 109 {the key `m` (a move of the selection; its start lets the pin go)} 32 {{inst R1} {inst V1}} U2 99 {the key `c` (a copy of the selection)} 64 $SEL3] {
        q_begin $PL_USER 400
        P 1000 ; R 1050 ; pl_key $key ; pl_hover 300 100
        set had [expr {([xschem get ui_state] & $bit) != 0}]
        catch {xschem abort_operation} ; esc ; esc
        set r [both $PL_USER "P 1000 ; R 1050 ; pl_key $key ; pl_hover 300 100 ; P 1150 ; R 1200"]
        check "Q2388-$tag $what BEGUN BETWEEN THE TWO PRESSES: the second press gives it up and no more: it ends as the same presses end with the setting 0, with the selection kept and nothing under way (it was under way; the same as with 0; selected; under way)" \
            [list $had [expr {[lindex $r 0] eq [lindex $r 1]}] [lindex $r 0 0] [lindex $r 0 1]] [list 1 1 $left 0]
    }
    set r [both $PL_USER {P 1000 ; R 1050 ; pl_key 109 ; pl_hover 300 100 ; P 1150 ; R 1200 ; P 1300 ; R 1350}]
    check "Q2388-U3 THE PRESS AFTER THAT ONE IS ASKED THE SAME WAY: Escape, the key `m`, Escape, and a third Escape 150 ms later with nothing under way: the third lets the selection go; with the setting 0 it stays" \
        [list [lindex $r 0 0] [lindex $r 1 0]] {{} {{inst R1} {inst V1}}}
    q_begin $PL_USER 400
    P 1000 ; R 1050 ; pl_key 119 ; pl_hover 300 100
    set had [expr {[under] != 0}]
    catch {xschem abort_operation} ; esc ; esc
    set r [both $PL_USER {P 1000 ; R 1050 ; pl_key 119 ; pl_hover 300 100 ; P 1150 ; R 1200}]
    check "Q2388-U4 A WIRE BEGUN BETWEEN THE TWO PRESSES (the key `w`): the second press gives the wire up and keeps the selection, as with the setting 0 (something was under way; the same as with 0; selected)" \
        [list $had [expr {[lindex $r 0] eq [lindex $r 1]}] [lindex $r 0 0]] [list 1 1 $SEL3]
    set SYM {catch {xschem place_symbol devices/res.sym} ; update idletasks ; pl_hover 300 100}
    q_begin $PL_USER 400
    uplevel #0 $SYM
    set had [expr {([xschem get ui_state] & 8192) != 0}]
    set gone 1 ; foreach s [pl_sel] { if {[lsearch -exact $SEL3 $s] >= 0} { set gone 0 } }
    catch {xschem abort_operation} ; esc
    set r [both $PL_USER "P 1000 ; R 1050 ; $SYM ; P 1150 ; R 1200"]
    check "Q2388-U5 A SYMBOL TAKEN IN HAND BETWEEN THE TWO PRESSES LETS THE SELECTION GO BY ITSELF (older): none of the three is selected while it is in hand, so nothing is left for the second press to let go and this row says nothing of a selection kept; it says the second press does what Escape did: the symbol is off the pointer and the sheet has the devices it had, as with the setting 0 (a symbol was in hand; none of the three selected beside it; the same as with 0; under way after)" \
        [list $had $gone [expr {[lindex $r 0] eq [lindex $r 1]}] [lindex $r 0 1]] {1 1 1 0}
    q_begin $PL_USER 400
    P 1000 ; R 1050 ; P 1150 256 ; R 1200
    set a [pl_sel]
    q_begin $PL_USER 400
    P 1000 ; R 1050
    xschem set semaphore 1
    P 1150 ; R 1200
    xschem set semaphore 0
    check "Q2388-U6 A MOUSE BUTTON HELD at the second press, and A BUSY WINDOW at the second press (a command of it under way): the selection stays in both" \
        [list $a [pl_sel]] [list $SEL3 $SEL3]
    # the stock keys with `persistent_command`: Escape ends the wire being drawn and the wire
    # command rests for the next click; the second Escape ends the command
    set WIRE {pl_key 119 ; pl_click 275 150 ; pl_hover 300 180}
    q_begin "$PL_STOCK ; set ::persistent_command 1" 400
    uplevel #0 $WIRE
    xschem select instance [pl_idx R1] ; xschem select instance [pl_idx V1]
    set s0 [pl_sel] ; set drawn [expr {([xschem get ui_state] & 1) != 0}]
    P 1000 ; R 1050
    set rest [pl_sel]
    P 1150 ; R 1200
    set a [pl_sel]
    P 1300 ; R 1350
    set ::persistent_command 0
    check "Q2388-U7 THE WIRE COMMAND THAT RESTS (the stock keys, `persistent_command` on, a wire being drawn, two devices selected): the first press ends the wire, the second ends the command that rested and keeps the selection, the third lets it go (a wire was being drawn; devices selected before; the selection after the first as before; after the second as before; after the third)" \
        [list $drawn [expr {[llength $s0] >= 2}] [expr {$rest eq $s0}] [expr {$a eq $s0}] [pl_sel]] {1 1 1 1 {}}
    catch {xschem abort_operation} ; esc ; esc ; xschem set_modify 0
}

# ── a display: the bindings, two windows, real keys ─────────────────────────────────────
if {!$GUI} {
    puts "skip: Q2388-B1 Q2388-W1 Q2388-W2 Q2388-W3 Q2388-W4 Q2388-W5 Q2388-K1 Q2388-K2 Q2388-K3 Q2388-K4 Q2388-K5 Q2388-K6 Q2388-K7 Q2388-K8 Q2388-K9 Q2388-K10 -- the canvas's bindings, a second window and real keys need a display"
} else {
    group B {
        set kp [bind .drw <KeyPress>] ; set kr [bind .drw <KeyRelease>]
        check "Q2388-B1 THE CANVAS'S OWN BINDINGS OF A KEY'S PRESS AND RELEASE HAND THE EVENT'S TIME ON as the last word of `xschem callback`" \
            [list [regexp {xschem callback %W %T %x %y %N 0 0 %s %t\s*$} $kp] [regexp {xschem callback %W %T %x %y %N 0 0 %s %t\s*$} $kr]] {1 1}
    }
    # real keys and a real pointer: python3, the X server's XTEST, an Xvfb of this machine
    set RK [file join $::here real_keys.py]
    set probe {} ; catch {exec python3 $RK $::env(DISPLAY) probe} probe
    set XT [string match {real_keys: ok*} $probe]
    proc rk {args} { catch {exec python3 $::RK $::env(DISPLAY) run {*}$args} o ; return $o }
    # The place of the next press is made first: the real pointer is moved into that window's
    # canvas, the window in front (`pointer`): from the window's own corner, above the canvas,
    # so that the canvas is entered also where the pointer rested in it. Where no real pointer
    # can be moved, or it did not arrive, the window is made the current one by a script
    # (`current`). Either way the press that follows goes through the canvas of the window
    # that is current.
    proc place_for_press {cv} {
        if {$::XT} {
            set top [winfo toplevel $cv]
            raise $top ; catch {update}
            set x [expr {[winfo rootx $cv] + [winfo width $cv] / 2}] ; set y [expr {[winfo rooty $cv] + [winfo height $cv] / 2}]
            rk m:[expr {[winfo rootx $top] + 5}],[expr {[winfo rooty $top] + 5}] w:40 m:[expr {$x + 40}],[expr {$y + 30}] m:$x,$y
            for {set i 0} {$i < 40} {incr i} {
                catch {update}
                if {[winfo containing [winfo pointerx .] [winfo pointery .]] eq $cv && [xschem get current_win_path] eq $cv} { return pointer }
                after 25
            }
        }
        xschem new_schematic switch $cv {} 0 ; catch {update}
        return current
    }
    group W {
        set TAB0 $::tabbed_interface
        set ::tabbed_interface 0 ; setup_tabbed_interface
        q_begin $PL_USER 400
        xschem new_schematic create {} [file join $scratch blk.sch] ; catch {update}
        set w [xschem get current_win_path]
        if {$w eq {.drw} || $w eq {}} {
            puts "skip: Q2388-W1 Q2388-W2 Q2388-W4 -- no second window was made here ([xschem get current_win_path])"
        } else {
            xschem unselect_all ; xschem select instance [pl_idx R1] ; catch {update}
            set two [pl_sel]
            set how [place_for_press .drw]
            P 1000 ; R 1050
            set on [list [xschem get current_win_path]]
            lappend how [place_for_press $w]
            P 1150 0 $w ; R 1200 $w
            lappend on [xschem get current_win_path]
            set s2 [pl_sel]
            xschem new_schematic switch .drw {} 0 ; catch {update}
            set s1 [pl_sel]
            check "Q2388-W1 TWO WINDOWS, A PRESS IN EACH WITHIN THE TIME: Escape in the main window, Escape in the second window 150 ms later: no double press, both selections stay (the window each press acted on; the second window's selection; the main window's) -- the place of each press was made by: $how" \
                [list $on $s2 $s1] [list [list .drw $w] $two $SEL3]
            set how [place_for_press $w]
            P 2000 0 $w ; R 2050 $w
            set on [list [xschem get current_win_path]]
            P 2150 0 $w ; R 2200 $w
            lappend on [xschem get current_win_path]
            set s2 [pl_sel]
            xschem new_schematic switch .drw {} 0 ; catch {update}
            check "Q2388-W2 A control: the two presses in the second window alone let ITS selection go and leave the main window's (the window each press acted on; the second window's selection; the main window's) -- the place of the presses was made by: $how" \
                [list $on $s2 [pl_sel]] [list [list $w $w] {} $SEL3]
            # A HELD KEY'S REPEATS FOLLOW THE POINTER INTO THE SECOND WINDOW: the hand's press
            # and the first repeats in the main window, the rest in the second one
            xschem new_schematic switch $w {} 0 ; xschem unselect_all ; xschem select instance [pl_idx R1] ; catch {update}
            set got {} ; set on {} ; set how {}
            foreach {t0 last} {5000 5980 9000 9820} {
                lappend how [place_for_press .drw]
                P $t0
                for {set t [expr {$t0 + 660}]} {$t <= $t0 + 780} {incr t 40} { R $t ; P $t }
                lappend on [xschem get current_win_path]
                lappend how [place_for_press $w]
                for {set t [expr {$t0 + 820}]} {$t <= $last} {incr t 40} { R $t $w ; P $t 0 $w }
                R [expr {$last + 20}] $w ; P [expr {$last + 50}] 0 $w
                lappend on [xschem get current_win_path]
                R [expr {$last + 100}] $w
                if {[xschem get current_win_path] ne $w} { xschem new_schematic switch $w {} 0 ; catch {update} }
                lappend got [pl_sel]
            }
            xschem new_schematic switch .drw {} 0 ; catch {update}
            check "Q2388-W4 A HELD KEY'S REPEATS CARRIED INTO THE SECOND WINDOW: Escape pressed and repeated in the main window, the pointer put into the second window, five repeats there, the let-go, a press 30 ms later: the second window's selection stays; the same with ONE repeat in the second window (its release and its press at one time, the first two events that window is handed): it stays; the main window's stays (the window each press acted on; the second window's selection after each; the main window's) -- the place of each press was made by: $how" \
                [list $on $got [pl_sel]] [list [list .drw $w .drw $w] [list $two $two] $SEL3]
            catch { xschem new_schematic switch $w {} 0 ; xschem set_modify 0 ; xschem new_schematic destroy $w {} 0 }
            catch {xschem new_schematic switch .drw {} 0} ; catch {update}
        }
        # two TABS of one window: one drawing area, a sheet of its own each
        set ::tabbed_interface 1 ; setup_tabbed_interface ; catch {update}
        q_begin $PL_USER 400
        xschem new_schematic create {} [file join $scratch blk.sch] ; catch {update}
        set w [xschem get current_win_path]
        if {$w eq {.drw} || $w eq {}} {
            puts "skip: Q2388-W3 Q2388-W5 -- no second tab was made here ([xschem get current_win_path])"
        } else {
            xschem unselect_all ; xschem select instance [pl_idx R1] ; catch {update}
            set two [pl_sel]
            xschem new_schematic switch .drw {} 0 ; catch {update}
            P 1000 ; R 1050
            xschem new_schematic switch $w {} 0 ; catch {update}
            P 1150 ; R 1200
            set s2 [pl_sel]
            P 1300 ; R 1350
            set s2b [pl_sel]
            xschem new_schematic switch .drw {} 0 ; catch {update}
            check "Q2388-W3 TWO TABS, A PRESS IN EACH WITHIN THE TIME: Escape in the first tab, the second tab taken in front, Escape 150 ms later: no double press, both selections stay; a further press 150 ms later in the second tab lets ITS selection go and leaves the first tab's (the second tab's selection after its first press; after its second; the first tab's)" \
                [list $s2 $s2b [pl_sel]] [list $two {} $SEL3]
            # A HELD KEY'S REPEATS IN THE SECOND TAB: the tab is taken in front while the key
            # is held (a click on a tab does that)
            xschem new_schematic switch $w {} 0 ; xschem unselect_all ; xschem select instance [pl_idx R1] ; catch {update}
            set got {}
            foreach {t0 pair} {5000 1 9000 0} {
                xschem new_schematic switch .drw {} 0 ; catch {update}
                P $t0
                for {set t [expr {$t0 + 660}]} {$t <= $t0 + 780} {incr t 40} { if {$pair} { R $t } ; P $t }
                xschem new_schematic switch $w {} 0 ; catch {update}
                for {set t [expr {$t0 + 820}]} {$t <= $t0 + 980} {incr t 40} { if {$pair} { R $t } ; P $t }
                R [expr {$t0 + 1000}] ; P [expr {$t0 + 1030}] ; R [expr {$t0 + 1080}]
                lappend got [pl_sel]
            }
            xschem new_schematic switch .drw {} 0 ; catch {update}
            check "Q2388-W5 A HELD KEY'S REPEATS IN THE SECOND TAB: Escape pressed and repeated in the first tab, the second tab taken in front while it is held, five repeats there, the let-go, a press 30 ms later: the second tab's selection stays, with repeats that are a release and a press at one time and with repeats that are presses alone; the first tab's stays (the second tab's selection after each; the first tab's)" \
                [list $got [pl_sel]] [list [list $two $two] $SEL3]
            catch { xschem new_schematic switch $w {} 0 ; xschem set_modify 0 ; xschem new_schematic destroy $w {} 0 }
            catch {xschem new_schematic switch .drw {} 0} ; catch {update}
        }
        set ::tabbed_interface $TAB0 ; setup_tabbed_interface ; catch {update}
    }

    if {!$XT} {
        puts "skip: Q2388-K1 Q2388-K2 Q2388-K3 Q2388-K4 Q2388-K5 Q2388-K6 Q2388-K7 Q2388-K8 Q2388-K9 Q2388-K10 -- the rows with a real key need python3, the X server's XTEST and a display that is an Xvfb of this machine ([string range $probe 0 120])"
    } else {
        # what the canvas is handed of Escape: {P|R time}, by a tag ahead of its own bindings
        set ::KEV {}
        bind Q2388 <KeyPress> {if {{%K} eq {Escape}} { lappend ::KEV [list P %t %W] }}
        bind Q2388 <KeyRelease> {if {{%K} eq {Escape}} { lappend ::KEV [list R %t %W] }}
        bindtags .drw [linsert [bindtags .drw] 0 Q2388]
        # the keyboard in the sheet, the pointer over it (a real motion), the three selected
        proc k_begin {ms} {
            q_begin $::PL_USER $ms
            raise . ; focus -force .drw ; catch {update}
            set x [expr {[winfo rootx .drw] + [winfo width .drw] / 2}] ; set y [expr {[winfo rooty .drw] + [winfo height .drw] / 2}]
            rk m:[expr {$x + 40}],[expr {$y + 30}] m:$x,$y
            for {set i 0} {$i < 40 && [focus] ne {.drw}} {incr i} { catch {update} ; after 25 }
            catch {update}
            set ::KEV {}
        }
        # the events of Escape are waited for: n of them, or until no more come
        proc k_wait {n} {
            set last -1
            for {set i 0} {$i < 240} {incr i} {
                catch {update} ; after 25
                if {[llength $::KEV] >= $n && [llength $::KEV] == $last} break
                if {$i % 8 == 7} { set last [llength $::KEV] }
            }
            catch {update}
        }
        # the times of the presses after the first one, and each press's distance to the
        # release before it, as the canvas was handed them
        proc k_seen {} {
            set t0 {} ; set pr {} ; set rel {} ; set o {}
            foreach e $::KEV {
                lassign $e k t
                if {$t0 eq {}} { set t0 $t }
                if {$k eq {R}} { set rel $t ; continue }
                if {$pr ne {}} { lappend o [list [expr {$t - $t0}] [expr {$rel eq {} ? {none} : $t - $rel}]] }
                set pr $t
            }
            return $o
        }
        # A real key that did not reach the canvas says nothing of the rule: fewer than `n`
        # presses of Escape were handed to it. ONE line that says so, and where the keyboard was.
        proc k_lost {row n} {
            set got 0 ; foreach e $::KEV { if {[lindex $e 0] eq {P}} { incr got } }
            if {$got >= $n} { return 0 }
            puts "skip: $row -- the real key did not reach the canvas here: it was handed $got of $n presses of Escape (the keyboard was in `[focus]`, the pointer over `[winfo containing [winfo pointerx .] [winfo pointery .]]`); nothing is said of the rule"
            return 1
        }
        # of a hold that the server repeated: {the repeats; the last press's distance to the
        # press before it}. A repeat is a press within 5 ms of the release before it.
        proc k_hold {seen} {
            set n 0 ; foreach s [lrange $seen 0 end-1] { lassign $s at lift ; if {$lift ne {none} && $lift <= 5} { incr n } }
            list $n [expr {[lindex $seen end 0] - ([llength $seen] > 1 ? [lindex $seen end-1 0] : 0)}]
        }
        group K {
            # 150 ms apart. The helper waits by the wall clock; what counts is the time the
            # server stamped: a case where the machine stretched the wait is tried again.
            set ok 0 ; set tried {}
            for {set n 0} {$n < 4 && !$ok} {incr n} {
                k_begin 400
                rk k:Escape w:100 k:Escape ; k_wait 4
                set seen [k_seen] ; lappend tried $seen
                lassign [lindex $seen 0] gap lift
                if {[llength $seen] == 1 && $gap <= 400 && $lift ne {none} && $lift > 5} { set ok 1 }
            }
            if {[k_lost Q2388-K1 2]} {
            } elseif {!$ok} {
                puts "skip: Q2388-K1 -- no two real presses came within the setting here: {press after the first one, ms; its distance to the release before it} of each try: $tried"
            } else {
                check "Q2388-K1 TWO REAL PRESSES OF ESCAPE 150 ms APART (the setting 400, two devices and a pin selected): nothing is selected after them (the canvas was handed the second press $gap ms after the first, $lift ms after the release)" \
                    [list [pl_sel] [xschem get lastsel]] [list {} 0]
            }
            k_begin 400
            rk k:Escape w:650 k:Escape ; k_wait 4
            set seen [k_seen]
            if {![k_lost Q2388-K2 2]} {
                check "Q2388-K2 TWO REAL PRESSES FURTHER APART THAN THE SETTING: the selection stays (the canvas was handed {press after the first, ms; distance to the release before it}: $seen)" \
                    [list [pl_sel] [expr {[lindex $seen end 0] > 400}]] [list $SEL3 1]
            }
            k_begin 400
            rk kd:Escape w:1500 ku:Escape ; k_wait 6
            set seen [k_seen]
            set far 0 ; set at1 1
            foreach s $seen { lassign $s at lift ; if {$at > 1200} { set far 1 } ; if {$lift eq {none} || $lift > 5} { set at1 0 } }
            if {[k_lost Q2388-K3 1]} {
            } elseif {[llength $seen] < 3 || !$far} {
                puts "skip: Q2388-K3 -- the server did not repeat the held key for longer than three times the setting here: {press after the first one, ms; its distance to the release before it}: $seen"
            } else {
                check "Q2388-K3 A REAL KEY HELD DOWN for 1.5 s, longer than three times the setting: the selection stays; the server repeated it [llength $seen] times, each press within 5 ms of the release before it (the first repeat after [lindex $seen 0 0] ms, the last after [lindex $seen end 0] ms)" \
                    [list [pl_sel] $at1] [list $SEL3 1]
            }
            k_begin 0
            rk k:Escape w:100 k:Escape ; k_wait 4
            if {![k_lost Q2388-K4 2]} {
                check "Q2388-K4 THE SETTING 0: two real presses 150 ms apart keep the selection (the canvas was handed: [k_seen])" [pl_sel] $SEL3
            }
            # The second Escape must come WITHIN the setting, or the time keeps the selection
            # and not what is under way: the run with the setting on is tried again where the
            # machine stretched the helper's waits, and its own times are the ones printed.
            foreach {tag key bit what left} [list K5 m 32 move {{inst R1} {inst V1}} K6 c 64 copy $SEL3] {
                set KEYS [list k:Escape w:60 k:$key w:60 m:[expr {[winfo rootx .drw] + [winfo width .drw] / 2 + 30}],[expr {[winfo rooty .drw] + [winfo height .drw] / 2 + 30}] w:60 k:Escape]
                set ok 0 ; set lost 0 ; set tried {}
                for {set n 0} {$n < 4 && !$ok && !$lost} {incr n} {
                    k_begin 400
                    rk {*}$KEYS ; k_wait 4
                    set seen [k_seen] ; lappend tried $seen
                    set on [list [pl_sel] [under] [pl_devs]]
                    catch {xschem abort_operation} ; esc ; esc ; xschem set_modify 0
                    if {[k_lost Q2388-$tag 2]} { set lost 1 } elseif {[llength $seen] == 1 && [lindex $seen 0 0] <= 400} { set ok 1 }
                }
                if {$lost} continue
                if {!$ok} {
                    puts "skip: Q2388-$tag -- the second real Escape did not come within the setting here, so the time would keep the selection and not the $what under way: {press after the first one, ms; its distance to the release before it} of each try: $tried"
                    continue
                }
                k_begin 0
                rk {*}$KEYS ; k_wait 4
                set off [list [pl_sel] [under] [pl_devs]]
                catch {xschem abort_operation} ; esc ; esc ; xschem set_modify 0
                if {[k_lost Q2388-$tag 2]} continue
                check "Q2388-$tag REAL KEYS: Escape, the key `$key` (a $what of the selection begun), Escape, all within the time: the second Escape gives the $what up and keeps the selection, as with the setting 0 (the same as with 0; selected; under way; with the setting on the canvas was handed the second Escape [lindex $seen 0 0] ms after the first, [lindex $seen 0 1] ms after the release)" \
                    [list [expr {$on eq $off}] [lindex $on 0] [lindex $on 1]] [list 1 $left 0]
            }
            # held for 1 s, let go, pressed again at once: the press after the hold comes
            # within the setting of the server's last repeat and far from the hand's press
            set ok 0 ; set lost 0 ; set tried {}
            for {set n 0} {$n < 4 && !$ok && !$lost} {incr n} {
                k_begin 400
                rk kd:Escape w:1000 ku:Escape w:30 k:Escape ; k_wait 4
                set seen [k_seen] ; lappend tried $seen
                set kept [pl_sel]
                if {[k_lost Q2388-K7 2]} { set lost 1 ; break }
                lassign [k_hold $seen] reps gap
                if {$reps == 0 || $gap <= 400} { set ok 1 }
            }
            if {$lost} {
            } elseif {!$ok} {
                puts "skip: Q2388-K7 -- the press after the hold did not come within the setting of the server's last repeat here: {press after the first one, ms; its distance to the release before it} of each try: $tried"
            } else {
                set said [expr {$reps ? "the server repeated the held key $reps times; the press after the hold came $gap ms after the last repeat, [lindex $seen end 1] ms after the release and [lindex $seen end 0] ms after the hand's first press" : "the server did NOT repeat the held key here; the second press came [lindex $seen end 0] ms after the first"}]
                check "Q2388-K7 A REAL KEY HELD for 1 s, LET GO AND PRESSED AGAIN at once (the setting 400): the selection stays ($said)" \
                    [list $kept [expr {[lindex $seen end 0] > 400}]] [list $SEL3 1]
            }
            # a setting longer than the server's repeat delay: the repeats come within it
            k_begin 2000
            rk kd:Escape w:1500 ku:Escape ; k_wait 6
            set seen [k_seen]
            set reps 0 ; foreach s $seen { lassign $s at lift ; if {$lift ne {none} && $lift <= 5 && $at <= 2000} { incr reps } }
            if {[k_lost Q2388-K8 1]} {
            } elseif {!$reps} {
                puts "skip: Q2388-K8 -- the server did not repeat the held key within the setting here: {press after the first one, ms; its distance to the release before it}: $seen"
            } else {
                check "Q2388-K8 A REAL KEY HELD DOWN for 1.5 s WITH THE SETTING 2000, longer than the server's repeat delay: the selection stays, though $reps repeats came within the setting (the first after [lindex $seen 0 0] ms)" \
                    [pl_sel] $SEL3
            }
            # the setting longer than the hold: the press after a hold that the server repeated
            # comes within the setting of the hand's press, and is a first press all the same
            k_begin 2000
            rk kd:Escape w:1200 ku:Escape w:30 k:Escape ; k_wait 4
            set seen [k_seen]
            lassign [k_hold $seen] reps gap
            if {[k_lost Q2388-K9 2]} {
            } elseif {!$reps || [lindex $seen end 0] > 2000 || [lindex $seen end 1] eq {none} || [lindex $seen end 1] <= 5} {
                puts "skip: Q2388-K9 -- no hold that the server repeated and a press after it within the setting came here: {press after the first one, ms; its distance to the release before it}: $seen"
            } else {
                check "Q2388-K9 A REAL KEY HELD for 1.2 s WITH THE SETTING 2000, LET GO AND PRESSED AGAIN at once: the selection stays, though that press came [lindex $seen end 0] ms after the hand's first press, within the setting (the server repeated the held key $reps times; a key the server repeated is no tap)" \
                    [pl_sel] $SEL3
            }
            # REAL KEYS AND THE REAL POINTER: held in the main window, the pointer carried into
            # a second window's sheet while it is held (the keyboard goes with it), let go
            # there, pressed again at once
            set TABK $::tabbed_interface
            set ::tabbed_interface 0 ; setup_tabbed_interface
            k_begin 400
            xschem new_schematic create {} [file join $scratch blk.sch] ; catch {update}
            set w [xschem get current_win_path]
            if {$w eq {.drw} || $w eq {}} {
                puts "skip: Q2388-K10 -- no second window was made here ([xschem get current_win_path])"
            } else {
                xschem unselect_all ; xschem select instance [pl_idx R1] ; catch {update}
                set two [pl_sel]
                bindtags $w [linsert [bindtags $w] 0 Q2388]
                set top [winfo toplevel $w]
                set x2 [expr {[winfo rootx $w] + [winfo width $w] / 2}] ; set y2 [expr {[winfo rooty $w] + [winfo height $w] / 2}]
                set how [place_for_press .drw] ; focus -force .drw ; catch {update}
                for {set i 0} {$i < 40 && [focus] ne {.drw}} {incr i} { catch {update} ; after 25 }
                set ::KEV {}
                rk kd:Escape w:900
                catch {update}
                raise $top ; catch {update}
                rk m:[expr {[winfo rootx $top] + 5}],[expr {[winfo rooty $top] + 5}] w:40 m:[expr {$x2 + 40}],[expr {$y2 + 30}] m:$x2,$y2 w:150 ku:Escape w:30 k:Escape
                k_wait 4
                # what the SECOND canvas was handed: its repeats, then the hand's press
                set rel {} ; set first {} ; set reps2 0 ; set tap {} ; set main 0
                foreach e $::KEV {
                    lassign $e k t cv
                    if {$k eq {R}} { set rel $t ; continue }
                    if {$cv ne $w} { incr main ; continue }
                    if {$first eq {}} { set first $t }
                    if {$rel ne {} && $t - $rel <= 5} { incr reps2 ; set tap {} } else { set tap [list [expr {$t - $first}] [expr {$rel eq {} ? {none} : $t - $rel}]] }
                }
                if {[xschem get current_win_path] ne $w} { xschem new_schematic switch $w {} 0 ; catch {update} }
                set s2 [pl_sel]
                xschem new_schematic switch .drw {} 0 ; catch {update}
                set s1 [pl_sel]
                if {[k_lost Q2388-K10 2]} {
                } elseif {!$main || !$reps2 || $tap eq {} || [lindex $tap 0] > 400} {
                    puts "skip: Q2388-K10 -- the case was not made here: the main canvas was handed $main presses of Escape, the second one $reps2 repeats and then a press {ms after its first; ms after the release}: $tap (the keyboard was in `[focus]`)"
                } else {
                    check "Q2388-K10 REAL KEYS AND THE REAL POINTER: Escape held in the main window, the pointer carried into the second window's sheet while it is held, let go there and pressed again at once: the second window's selection stays, and the main window's (the main canvas was handed $main presses, the second one $reps2 repeats and then the hand's press [lindex $tap 0] ms after the first of them, [lindex $tap 1] ms after the release; the place of the first press was made by: $how)" \
                        [list $s2 $s1] [list $two $SEL3]
                }
                catch { xschem new_schematic switch $w {} 0 ; xschem set_modify 0 ; xschem new_schematic destroy $w {} 0 }
                catch {xschem new_schematic switch .drw {} 0} ; catch {update}
            }
            set ::tabbed_interface $TABK ; setup_tabbed_interface ; catch {update}
        }
        bindtags .drw [lsearch -all -inline -not -exact [bindtags .drw] Q2388]
    }
}

# ── the session log ─────────────────────────────────────────────────────────────────────
if {[logfile] eq {}} {
    puts "skip: Q2388-L1 Q2388-L2 Q2388-L3 Q2388-L4 Q2388-L5 Q2388-C1 -- the session log is off here (--nolog); they run with --logdir and on the display lane of the full regression"
} else {
    set DEL {pl_hover 275 70 ; pl_key 65535}
    # R1's lower pin clicked (pin selection on), RD's column added by a rectangle with Shift
    set PICK {pl_click 200 30 ; pl_drag 300 -60 400 60 1}
    proc unsel_lines {lines} { set n 0 ; foreach l $lines { if {[string match {xschem unselect_all*} $l]} { incr n } } ; return $n }
    group L {
        set ON "$PL_USER ; set ::en_pin_select 1 ; set ::double_escape_deselects_ms 400"
        set OFF "$PL_USER ; set ::en_pin_select 1 ; set ::double_escape_deselects_ms 0"
        set r0 [session $OFF $PICK]
        set picked [dict get $r0 sess]
        set r [session $ON "$PICK ; P 1000 ; R 1050 ; P 1150 ; R 1200" [list $DEL]]
        lassign [parts $r] lines sess further
        check "Q2388-L1 THE LINE: a pin and RD's column selected, two presses 150 ms apart: the log gains ONE line `xschem unselect_all`, its last, behind the lines of the picks; the session ends with nothing selected; the log given again in this xschem and in a fresh one with no display ends the same way, and the Delete key deletes nothing in both (objects were selected before; the lines but the last are those of the picks alone; the last line; lines of that command; selected; the replays as the session)" \
            [list [expr {[llength [dict get $picked sel]] > 1}] [expr {[lrange $lines 0 end-1] eq [dict get $r0 lines]}] [lindex $lines end] [unsel_lines $lines] [dict get $sess sel] [same $r]] \
            {1 1 {xschem unselect_all} 1 {} 1}
        if {![same $r]} { puts "FAIL-why: [why $r]" }
        set r [session $ON "$PICK ; P 1000 ; R 1050 ; P 1700 ; R 1750"]
        set r2 [session $ON "$PICK ; P 1000 ; for {set t 1660} {\$t < 2700} {incr t 40} { R \$t ; P \$t } ; R 2700"]
        check "Q2388-L2 NO LINE WHERE NOTHING IS LET GO: two presses 700 ms apart, and a key held down for 1.7 s: the log holds the lines of the picks alone and the selection is the picks' (the lines; the selection; the replays as the session, for each)" \
            [list [expr {[dict get $r lines] eq [dict get $r0 lines]}] [expr {[dict get $r sess] eq $picked}] [same $r] \
                  [expr {[dict get $r2 lines] eq [dict get $r0 lines]}] [expr {[dict get $r2 sess] eq $picked}] [same $r2]] {1 1 1 1 1 1}
        set r [session $ON "$PICK ; P 1000 ; R 1050 ; P 1150 ; R 1200 ; P 1300 ; R 1350 ; P 1450 ; R 1500"]
        check "Q2388-L3 A THIRD AND A FOURTH QUICK PRESS DO NOTHING MORE: four presses 150 ms apart: ONE line `xschem unselect_all`, nothing selected, the replays as the session" \
            [list [unsel_lines [dict get $r lines]] [dict get [dict get $r sess] sel] [same $r]] {1 {} 1}
        set r [session "$ON ; set ::escape_deselects 1" "$PICK ; P 1000 ; R 1050 ; P 1150 ; R 1200"]
        set ::escape_deselects 0
        check "Q2388-L4 WITH `escape_deselects` ON the first press writes the line, as before, and the second writes none: ONE line `xschem unselect_all`, nothing selected, the replays as the session" \
            [list [unsel_lines [dict get $r lines]] [dict get [dict get $r sess] sel] [same $r]] {1 {} 1}
        # devices alone: the start of a move lets a selected pin go and writes no line for it
        # (older, the same with the setting 0; the issue file's Limits)
        set STEPS "pl_click 200 0 ; pl_drag 300 -60 400 60 1 ; P 1000 ; R 1050 ; pl_key 109 ; pl_hover 300 100 ; P 1150 ; R 1200"
        set r [session $ON $STEPS] ; set rz [session $OFF $STEPS]
        check "Q2388-L5 A MOVE BEGUN BETWEEN THE TWO PRESSES (R1 and RD's column selected): the log holds the lines it holds with the setting 0, none of them `xschem unselect_all`, and the session ends as with the setting 0 (the lines the same; lines of that command; the end the same; the replays as the session)" \
            [list [expr {[dict get $r lines] eq [dict get $rz lines]}] [unsel_lines [dict get $r lines]] [expr {[dict get $r sess] eq [dict get $rz sess]}] [same $r]] {1 0 1 1}
        if {![same $r]} { puts "FAIL-why: [why $r]" ; puts "FAIL-why (the setting 0): same [same $rz] [why $rz]" }
    }
    # THE CONTROL: the setting as shipped. The lines of the same presses, as the code before
    # this change writes them: this row is green there too.
    group C {
        set ::double_escape_deselects_ms [expr {[string is integer -strict $SHIPPED] ? $SHIPPED : 0}]
        set r [session $PL_STOCK "pl_click 200 0 ; pl_drag 300 -60 400 60 1 ; P 1000 ; R 1050 ; P 1150 ; R 1200 ; pl_key $ESC ; pl_key $ESC"]
        set lines [dict get $r lines]
        check "Q2388-C1 A STOCK SESSION, THE SETTING AS IT IS SHIPPED: R1 clicked, RD's column added by a rectangle with Shift, then Escape twice 150 ms apart and twice with no time: the log holds the two lines of the picks and no other, the selection is the picks', the replays end as the session (the lines; lines in all; devices selected; the replays as the session)" \
            [list [string match {xschem select_at *} [lindex $lines 0]] [string match {xschem select_inside *} [lindex $lines 1]] [llength $lines] [seldevs [dict get $r sess]] [same $r]] \
            {1 1 2 {R1 RD l10 l9} 1}
        if {![same $r]} { puts "FAIL-why: [why $r]" }
        puts "note: Q2388-C1 the lines: $lines"
    }
}

group D {
    set fd [open [file join $repo src xschem.tcl]] ; set xt [read $fd] ; close $fd
    set fd [open [file join $repo src cadence_style_rc]] ; set rc [read $fd] ; close $fd
    check "Q2388-D1 THE SETTING IS SHIPPED OFF and the Cadence key file switches it on: `set_ne double_escape_deselects_ms 0` in src/xschem.tcl, `set double_escape_deselects_ms 400` in src/cadence_style_rc (each a line of its own); a session that sourced no key file has it 0" \
        [list [regexp -line {^set_ne double_escape_deselects_ms 0$} $xt] [regexp -line {^set double_escape_deselects_ms 400$} $rc] $SHIPPED] {1 1 0}
    # Escape's lines of a key list: the text behind the key's name, the page's entities undone
    proc esc_lines {f} {
        set fd [open $f] ; set o {}
        foreach l [split [read $fd] \n] { if {[regexp {^-\s+Escape\s+(.*\S)\s*$} $l -> what]} { lappend o [string map {&gt; > &lt; < &amp; &} $what] } }
        close $fd ; return $o
    }
    set kh [esc_lines [file join $repo src keys.help]]
    set man [esc_lines [file join $repo doc xschem_man commands.html]]
    # a line that speaks of unselecting names the setting that decides it
    set named 1 ; foreach l $kh { if {[regexp -nocase {unselect} $l] && ![regexp {escape_deselects} $l]} { set named 0 } }
    check "Q2388-D2 THE KEY LIST SAYS WHAT IS TRUE OF ESCAPE, and the manual's copy says the same: Escape's lines of src/keys.help ([llength $kh] of them) are those of doc/xschem_man/commands.html; each that speaks of unselecting names the setting that decides it; one names `escape_deselects is on`, one `double_escape_deselects_ms` (lines there are; the two files the same; the setting named in each; the two settings)" \
        [list [expr {[llength $kh] > 0}] [expr {$kh eq $man}] $named [regexp {\mescape_deselects is on} [join $kh \n]] [regexp {\mdouble_escape_deselects_ms\M} [join $kh \n]]] {1 1 1 1 1}
}

finish
