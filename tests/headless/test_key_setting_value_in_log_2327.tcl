# test_key_setting_value_in_log_2327.tcl -- issue 2327 (doc/claude/issues/2327-*.md), its part
# about keys.
#
# A KEY THAT CHANGES A SETTING OF THE MENU BAR WRITES THE SETTING'S VALUE INTO THE SESSION LOG,
# AS A PICK OF THE SETTING'S ENTRY DOES. The keys that tick an entry of the bar or move a radio
# group wrote nothing (`:` for `Flat netlist`, `5`, Ctrl-b, Alt-b, `_`, Alt-x, Alt-z, Ctrl-$,
# Ctrl-Shift-V, the chord a user gives the grid's action) or a switch with no value (the key of
# `Show netlist after netlist command`): a log given again left the entries as the replaying
# xschem had them, and the netlist written next was the other one. The code such a key runs now
# calls one writer (setting_by_hand_logged: callback.c and action_registry.tcl), which writes
# the two lines of a pick of the setting's entry.
#
#   K2327-U*  every arm: what the writer hands the log for a setting that no entry shows
#   K2327-A*  a display: each key given to the engine's key entry (`xschem callback`), and what
#             the log is handed: the setting's line with the value the key left, then the
#             entry's command; a second press, the value it ends on
#   K2327-I*  a display: the three ways a hand closes the Info window
#   K2327-D*  a display and the session log (--logdir): an entry whose command runs a key's
#             action writes the setting's line once
#   K2327-R*  a display: REAL keys (made by the X server) in a second xschem with the session
#             log on, the stock keys; that log given again in a third, fresh xschem and in one
#             where every setting already stood at the session's last value
#   K2327-C*  the same with the Cadence key set (a workarea file that reads src/cadence_style_rc)
#   K2327-R7, R8  the stock session's log given again in an xschem with NO display
#   K2327-W*  a display: the window in front carries no menu bar (the drawing area alone on the
#             screen: `xschem fullscreen` twice): the keys' lines are the lines with the bars on,
#             in the main window, in a second tab and in a second window; and the bar a
#             second window carries when it comes back
#   K2327-F*  a display: the same state reached by the REAL key `\` pressed twice in a second
#             xschem, the six keys of the settings the engine keeps a copy of, and that log
#             given again in a third xschem: the engine's values and the next netlist's format
#   K2327-B*  a display: the key `:` with the product's OWN box (`alert_` as it is, no stand-in)
#             answered by a real Return: the only row with the real box; every other row
#             answers the box by a stand-in that returns at once
#   K2327-P*  a display: the command palette by real keys (Ctrl-Shift-P, the entry's words,
#             Return): what an entry that changes a setting of the bar leaves in the log (the
#             setting's line where the bar's entry has no command; nothing of the bar's entry
#             where the palette's command is another one), and that log given again; the
#             palette's own road with rows of this suite's own: a command that is the bar
#             entry's, and where the door writes nothing
#
# Seen red on the code before the cure: doc/claude/left_1915_batch/receipts/R15-S-fix.md (its
# part on the keys).
source [file join [file dirname [info script]] scratch.tcl]
set suite_name key_setting_2327
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
set ::autosave_backup 0

proc put {file text} { set f [open $file w] ; fconfigure $f -translation binary ; puts -nonewline $f $text ; close $f }
proc lines_of {text} {
    set o {}
    foreach l [split [string trim $text] \n] { if {[string trim $l] ne {}} { lappend o [string trim $l] } }
    return $o
}
proc live {lines} {
    set o {}
    foreach l $lines { if {[string index $l 0] ne {#}} { lappend o $l } }
    return $o
}
# a box that a key's action says (`alert_ { enabling flat netlist} {}`) waits for nobody here
catch {rename ::alert_ ::alert_k2327}
proc ::alert_ {args} { return 1 }

# what `xschem log_action` is handed, kept here while ::spy_on is 1 (the stand-in answers
# `-emitted` with 0 and writes nothing)
set ::spy {} ; set ::spy_on 0
rename ::xschem ::xschem_wask2327
proc ::xschem {args} {
    if {$::spy_on && [lindex $args 0] eq {log_action}} {
        lappend ::spy [lrange $args 1 end]
        if {[lindex $args 1] eq {-emitted}} { return 0 }
        return
    }
    return [uplevel 1 [list ::xschem_wask2327 {*}$args]]
}
# one action under the spy: the lines handed to the log (each line of a command trimmed)
proc spied {script} {
    set ::spy {} ; set ::spy_on 1
    set rc [catch {uplevel #0 $script} e]
    set ::spy_on 0
    set o {}
    foreach a $::spy { if {![string match -* [lindex $a 0]]} { lappend o {*}[lines_of [lindex $a 0]] } }
    return [list $rc $o]
}
proc val {v} { if {[catch {set ::$v} r]} { return (unset) } ; return $r }

# ---------------------------------------------------------------------------------------
group U {
    unset -nocomplain ::k2327_a ::k2327_gone
    set ::k2327_a 7
    set a [spied {::setting_by_hand_logged k2327_a}]
    set {::k2327 b} {two words}
    set b [spied {::setting_by_hand_logged {k2327 b}}]
    set c [spied {::setting_by_hand_logged k2327_gone}]
    set d [spied {::setting_by_hand_logged ::k2327_a}]
    check "K2327-U1 THE WRITER, FOR A SETTING THAT NO ENTRY SHOWS: the setting's line alone, with the value it has; a name and a value with a space are one word each; a variable that is not there hands the log nothing; the name with its two colons is the same setting (each: raised, the lines)" \
        [list $a $b $c $d] [list {0 {{set ::k2327_a 7}}} {0 {{set {::k2327 b} {two words}}}} {0 {}} {0 {{set ::k2327_a 7}}}]
    unset -nocomplain ::k2327_a {::k2327 b}
    # the command of View > Show / Hide > `Show ERC Info window`, which is a line of the log:
    # where no display is it raises nothing; where one is, the window follows the tick
    set was [val show_infowindow]
    set got {}
    foreach v {0 1 0} {
        set ::show_infowindow $v
        set rc [catch {infowindow_follows_tick} e]
        catch {update}
        lappend got [list $rc [expr {$GUI && [winfo exists .infotext] ? [winfo ismapped .infotext] : {-}}]]
    }
    set ::show_infowindow $was
    check "K2327-U2 THE COMMAND OF THE INFO WINDOW'S ENTRY RAISES NOTHING WHERE NO DISPLAY IS, and where one is the window follows the tick (the tick at 0, 1, 0: raised, the window on the screen)" \
        $got [expr {$GUI ? {{0 0} {0 1} {0 0}} : {{0 -} {0 -} {0 -}}}]
}

# ---------------------------------------------------------------------------------------
# the entry of the main window's menu bar that shows a setting at its value: its command, as
# lines, and whether the entry is marked
proc bar_entry {var} {
    set q [list .menubar]
    while {[llength $q]} {
        set m [lindex $q 0] ; set q [lrange $q 1 end]
        set n [$m index end] ; if {$n eq {none}} continue
        for {set i 0} {$i <= $n} {incr i} {
            set ty [$m type $i]
            if {$ty eq {cascade}} { set s [$m entrycget $i -menu] ; if {$s ne {} && [winfo exists $s]} { lappend q $s } ; continue }
            if {$ty ni {checkbutton radiobutton} || [string trimleft [$m entrycget $i -variable] :] ne $var} continue
            if {$ty eq {radiobutton} && [$m entrycget $i -value] ne [val $var]} continue
            set on [expr {$ty eq {radiobutton} ? 1 : ([val $var] eq [$m entrycget $i -onvalue])}]
            return [list [lines_of [$m entrycget $i -command]] $on [$m entrycget $i -label]]
        }
    }
    return {{} ? ?}
}
# the value a key leaves, from the value it found
proc next_of {var b} {
    switch -- $var {
        hide_symbols { return [expr {($b + 1) % 3}] }
        netlist_type { set o {spice vhdl verilog tedax symbol spectre} ; return [lindex $o [expr {([lsearch -exact $o $b] + 1) % 6}]] }
        default      { return [expr {$b ? 0 : 1}] }
    }
}
# the mark of the entry that shows a setting at a value: a ticked entry is marked at 1, the
# radio entry of the value is the marked one
proc mark_of {var v} { expr {$var in {hide_symbols netlist_type} ? 1 : $v} }
# one press of a key through the engine's key entry, under the spy
proc press {ks st} { return [spied [list xschem callback .drw 2 300 300 $ks 0 0 $st]] }

group A {
    if {!$GUI} {
        puts "skip: K2327-A1 K2327-A2 K2327-A3 K2327-A4 K2327-A5 K2327-A6 K2327-A7 K2327-A8 K2327-A9 K2327-A10 K2327-A11 K2327-A12 K2327-I1 K2327-D1 K2327-D2 there is no display: no key reaches the sheet and no menu is built (they run on the display arm and with --logdir)"
    } else {
        fresh ; set ::autosave_backup 0
        set cc $::cadence_compat
        # name, keysym, state, the setting, the words of the row
        foreach {row ks st var what} {
            A1 58  1 flat_netlist   {the key `:` (Options > Netlist format / Symbol mode > `Flat netlist`)}
            A2 53  0 only_probes    {the key `5` (Highlight > `View only Probes`)}
            A3 98  4 sym_txt        {Ctrl-b (View > Show / Hide > `Symbol text`)}
            A4 98  8 hide_symbols   {Alt-b (Symbol > Show symbols > its three entries)}
            A5 95  1 change_lw      {the key `_` (View > `Toggle variable line width`)}
            A6 120 8 draw_crosshair {Alt-x (Options > Crosshair > `Draw crosshair`)}
            A7 36  5 draw_window    {Ctrl-$ (Options > `No XCopyArea drawing model`)}
            A8 65  0 netlist_show   {the key `A` (Simulation > `Show netlist after netlist command`)}
            A9 86  5 netlist_type   {Ctrl-Shift-V (Options > Netlist format / Symbol mode: the six formats)}
            A10 122 8 snap_cursor   {Alt-z with the Cadence switch on (Options > Crosshair > `Draw snap cursor`)}
            A11 103 4 draw_grid     {Ctrl-g given to the grid's action, as the Cadence key set gives it (Options > `Draw grid`)}
        } {
            if {$row eq {A10}} { set ::cadence_compat 1 }
            if {$row eq {A11}} { xschem bind key 103 ctrl canvas view.toggle_draw_grid }
            set got {} ; set exp {} ; set v0 [val $var]
            # twice: the value the key leaves, and the value the next press leaves
            foreach n {1 2} {
                set b [val $var]
                set r [press $ks $st]
                set a [val $var]
                lassign [bar_entry $var] cmd on lab
                lappend got [list $a $r $on]
                lappend exp [list [next_of $var $b] [list 0 [concat [list "set ::$var [next_of $var $b]"] $cmd]] [mark_of $var [next_of $var $b]]]
            }
            # a group of more than two values: on to where it began
            for {set k 0} {$k < 6 && [val $var] ne $v0} {incr k} { press $ks $st }
            check "K2327-$row $what: THE LOG IS HANDED THE SETTING'S LINE WITH THE VALUE THE KEY LEFT, then the command of the entry that shows it (where it has one), as a pick of that entry is; the next press, the value it ends on (each press: the value after it, {raised, the lines}, the entry's mark, which follows the value)" $got $exp
            set ::cadence_compat $cc
        }
        # the words themselves, for three of them (read from the running program first)
        set ::flat_netlist 0
        set r [press 58 1] ; set f1 $::flat_netlist
        press 58 1
        if {$::only_probes} { press 53 0 }
        set p [press 53 0] ; press 53 0
        set ::netlist_show 0
        set s [press 65 0] ; press 65 0
        check "K2327-A12 THE WORDS: `:` from unticked hands the log `set ::flat_netlist 1` and the entry's command, which reads the setting; `5` the probes' line and the command that gives the tick to the engine; the key `A` the setting's line, and its entry has no command (the value; the three: raised, the lines)" \
            [list $f1 $r $p $s] \
            [list 1 [list 0 [list {set ::flat_netlist 1} {if { $flat_netlist==1 } {xschem set flat_netlist 1} else { xschem set flat_netlist 0}}]] \
                    [list 0 [list {set ::only_probes 1} {xschem only_probes $::only_probes}]] \
                    [list 0 [list {set ::netlist_show 1}]]]

        # ---- the Info window: Escape in it, its `Dismiss` button and its corner -----------
        set got {}
        if {![winfo exists .infotext]} { catch {infowindow} }
        foreach {how script} [list escape {uplevel #0 [bind .infotext <Escape>]} dismiss {.infotext.f2.dismiss invoke} corner {uplevel #0 [wm protocol .infotext WM_DELETE_WINDOW]}] {
            set ::show_infowindow 1 ; catch {wm deiconify .infotext} ; update
            set r [spied $script] ; update
            lappend got [list $how $::show_infowindow [winfo ismapped .infotext] $r]
        }
        lassign [bar_entry show_infowindow] cmd on lab
        set one [list 0 [concat [list {set ::show_infowindow 0}] $cmd]]
        check "K2327-I1 THE INFO WINDOW CLOSED BY A HAND (Escape in it, its `Dismiss` button, its corner): the window goes, View > Show / Hide > `Show ERC Info window` is unticked, and the log is handed the setting's line with 0 and the entry's command (each way: the setting, the window still there, {raised, the lines})" \
            $got [list [list escape 0 0 $one] [list dismiss 0 0 $one] [list corner 0 0 $one]]

        # ---- an entry whose command runs a key's action: the setting's line once ---------
        set LOG {} ; catch {set LOG [xschem get actionlog_filename]}
        if {$LOG eq {} || ![file exists $LOG]} {
            puts "skip: K2327-D1 K2327-D2 there is no session log on this arm: what the wrapper of a menu pick adds is read from the log's file (they run with --logdir)"
        } else {
            catch {destroy .k2327}
            toplevel .k2327 ; menu .k2327.mb ; .k2327 configure -menu .k2327.mb
            menu .k2327.mb.t -tearoff 0 ; .k2327.mb add cascade -label T -menu .k2327.mb.t
            .k2327.mb.t add checkbutton -label {Flat, by the key's action} -variable flat_netlist -command {xschem callback .drw 2 300 300 58 0 0 1}
            update
            lassign [bar_entry flat_netlist] cmd on lab
            proc picked {} {
                set ::flat_netlist 0
                set n0 [file size $::LOG]
                set rc [catch {.k2327.mb.t invoke 0} e] ; update
                set f [open $::LOG r] ; seek $f $n0 ; set new [read $f] ; close $f
                return [list $rc $::flat_netlist [live [lines_of $new]]]
            }
            # Tk ticks the entry (1), its command runs the key's action (0): the value that stands is 0
            check "K2327-D1 AN ENTRY WHOSE COMMAND RUNS THE KEY'S ACTION WRITES THE SETTING'S LINE ONCE: the action wrote the line with the value that stands, and the wrapper of the pick adds no second one and no copy of the entry's command (raised, the value, what the log's file gained)" \
                [picked] [list 0 0 [concat [list {set ::flat_netlist 0}] $cmd]]
            # a control: with the wrapper's question about the setting's own line answered no, the second line comes
            rename ::menu_pick_logged_setting ::mpls_k2327
            proc ::menu_pick_logged_setting {log0 var val} { return 0 }
            set c [picked]
            rename ::menu_pick_logged_setting {} ; rename ::mpls_k2327 ::menu_pick_logged_setting
            check "K2327-D2 A CONTROL OF THE ROW ABOVE: where the wrapper is told that the pick wrote no line of the setting, the setting's line stands twice" \
                $c [list 0 0 [concat [list {set ::flat_netlist 0}] $cmd [list {set ::flat_netlist 0}]]]
            destroy .k2327 ; update
            set ::flat_netlist 0
        }
        fresh ; set ::autosave_backup 0
    }
}

# ---------------------------------------------------------------------------------------
# the sessions with real keys and their replays, each in a second xschem
set RK [file join $here real_keys.py]
set RC [file join $scratch rck2327]
proc write_rc {simdir} {
    file mkdir $simdir
    wfile $::RC "set XSCHEM_LIBRARY_DEFS {$::XSCHEM_LIBRARY_DEFS}\nset library_registry_defs_only 1\nset XSCHEM_LIBRARY_PATH {}\nset no_recent_files 1\nset startup_quiz 0\nset autosave_backup 0\nset netlist_dir {$simdir}"
}
set COMMONK2327 {
set ::autosave_backup 0
set ::boxes 0
foreach b {tk_messageBox alert_ ask_save already_open_question input_line} { catch {rename ::$b ::${b}_ck2327} }
proc ::tk_messageBox {args} { incr ::boxes ; return no }
proc ::alert_ {args} { incr ::boxes ; return 1 }
proc ::ask_save {args} { incr ::boxes ; return {} }
proc ::already_open_question {args} { incr ::boxes ; return ok }
proc ::input_line {args} { incr ::boxes ; return {} }
proc val {v} { if {[catch {set ::$v} r]} { return (unset) } ; return $r }
proc lines_of {text} {
    set o {}
    foreach l [split [string trim $text] \n] { if {[string trim $l] ne {}} { lappend o [string trim $l] } }
    return $o
}
# the entry of the menu bar that shows a setting at its value: {its command as lines, marked, its label}
proc bar_entry {var} {
    set q [list .menubar]
    while {[llength $q]} {
        set m [lindex $q 0] ; set q [lrange $q 1 end]
        set n [$m index end] ; if {$n eq {none}} continue
        for {set i 0} {$i <= $n} {incr i} {
            set ty [$m type $i]
            if {$ty eq {cascade}} { set s [$m entrycget $i -menu] ; if {$s ne {} && [winfo exists $s]} { lappend q $s } ; continue }
            if {$ty ni {checkbutton radiobutton} || [string trimleft [$m entrycget $i -variable] :] ne $var} continue
            if {$ty eq {radiobutton} && [$m entrycget $i -value] ne [val $var]} continue
            set on [expr {$ty eq {radiobutton} ? 1 : ([val $var] eq [$m entrycget $i -onvalue])}]
            return [list [lines_of [$m entrycget $i -command]] $on [$m entrycget $i -label]]
        }
    }
    return {{} ? ?}
}
# THE ENGINE'S OWN VALUE of a setting that no `xschem get` answers, read by one key further on:
# the key switches the engine's value and writes the menu's variable from it, so the variable
# after one press tells what the engine held; further presses put it back. No line is written
# meanwhile (the scope of `xschem log_action -suppress`).
proc engine_of {var} {
    set r ?
    catch {xschem log_action -suppress push}
    catch {
        switch -- $var {
            only_probes  { xschem callback .drw 2 300 300 53 0 0 0 ; set r [expr {$::only_probes ? 0 : 1}] ; xschem callback .drw 2 300 300 53 0 0 0 }
            sym_txt      { xschem callback .drw 2 300 300 98 0 0 4 ; set r [expr {$::sym_txt ? 0 : 1}] ; xschem callback .drw 2 300 300 98 0 0 4 }
            hide_symbols { xschem callback .drw 2 300 300 98 0 0 8 ; set r [expr {($::hide_symbols + 2) % 3}] ; xschem callback .drw 2 300 300 98 0 0 8 ; xschem callback .drw 2 300 300 98 0 0 8 }
            default      { set r [xschem get $var] }
        }
    }
    catch {xschem log_action -suppress pop}
    return $r
}
set ::SETTINGS {flat_netlist only_probes sym_txt hide_symbols change_lw draw_crosshair draw_window netlist_show netlist_type snap_cursor draw_grid show_infowindow}
proc settings {} {
    set o {}
    foreach v $::SETTINGS { lappend o $v [val $v] ; lappend o mark:$v [lindex [bar_entry $v] 1] }
    foreach v {only_probes sym_txt hide_symbols change_lw draw_window netlist_type} { lappend o engine:$v [engine_of $v] }
    lappend o info-window [expr {[winfo exists .infotext] && [winfo ismapped .infotext]}]
    lappend o sheet [list [xschem get wires] [xschem get instances] [xschem get modified]]
    return $o
}
# the `Netlist` press of the menu bar: the file it writes (copied), and the text windows it brings
proc netlist_press {to} {
    set f [file join $::netlist_dir tb.spice]
    file delete -force $f
    set w0 {} ; foreach w [winfo children .] { if {[string match .win* $w]} { lappend w0 $w } }
    set rc [catch {.menubar invoke [.menubar index Netlist]} e] ; update
    set n 0 ; foreach w [winfo children .] { if {[string match .win* $w] && $w ni $w0} { incr n ; catch {destroy $w} } }
    update
    if {![file exists $f]} { return [list nofile $rc [string range $e 0 80]] }
    file copy -force $f $to
    return [list written $n]
}
proc report {what} {
    set f [open {@OUT@} w] ; puts $f $what ; close $f
    catch {xschem set_modify 0}
    exit
}
after 200000 {report {waiting: the second xschem did not come to its end}}
}
set KEYPROCSK2327 {
# the keyboard in the sheet and the pointer over it, each waited for with a bound
proc kbd {{w .drw}} {
    catch {wm deiconify [winfo toplevel $w]} ; catch {raise [winfo toplevel $w]}
    for {set k 0} {$k < 100} {incr k} {
        catch {focus -force $w} ; catch {update}
        if {[focus] eq $w} { return 1 }
        after 50
    }
    return [focus]
}
proc ptr {} { event generate .drw <Motion> -warp 1 -x 300 -y 300 ; catch {update} }
# one REAL key (made by the X server), and the value of its setting waited for with a bound
proc key {name chord var {w .drw}} {
    xschem log_action "# key: $name"
    set b [val $var] ; set kb [kbd $w] ; if {$w eq {.drw}} ptr
    set r {} ; catch {exec python3 {@RK@} $::env(DISPLAY) run k:$chord} r
    for {set k 0} {$k < 120 && [val $var] eq $b} {incr k} { after 50 ; catch {update} }
    catch {update}
    lassign [bar_entry $var] cmd on lab
    lappend ::keys $name [list var $var before $b after [val $var] kbd $kb mark $on cmd $cmd sent [string range $r 0 30]]
}
# the window as the sessions have it, and the X server's real keys asked for
proc begin {} {
    set ::keys {}
    wm geometry . 1100x800+40+40 ; update
    set probe {} ; catch {exec python3 {@RK@} $::env(DISPLAY) probe} probe
    if {![string match {real_keys: ok*} $probe]} { report [list nokeys $probe] }
}
# the files the `Netlist` press of the menu bar writes (the folder emptied first), the text
# windows it brings closed again
proc netlist_files {} {
    foreach f [glob -nocomplain -directory $::netlist_dir *] { file delete -force $f }
    set w0 {} ; foreach w [winfo children .] { if {[string match .win* $w]} { lappend w0 $w } }
    catch {.menubar invoke [.menubar index Netlist]} ; update
    set n 0 ; foreach w [winfo children .] { if {[string match .win* $w] && $w ni $w0} { incr n ; catch {destroy $w} } }
    update
    return [list [lsort [glob -nocomplain -tails -directory $::netlist_dir *]] $n]
}
}
set SESSIONK2327 "$KEYPROCSK2327\n"
append SESSIONK2327 {
proc go {} {
    begin
    foreach {name chord var} $::KEYS1 { key $name $chord $var }
    xschem log_action "# key: N1"
    set net1 [netlist_press {@SESSION_SPICE@}]
    foreach {name chord var} $::KEYS2 { key $name $chord $var }
    xschem log_action "# key: N2"
    set net2 [netlist_press {@SESSION_SPICE@.2}]
    foreach {name chord var} $::KEYS3 { key $name $chord $var }
    # the Info window, shown by its entry's own way and closed by a real Escape typed in it
    set info none
    if {[winfo exists .infotext]} {
        set ::show_infowindow 1 ; wm deiconify .infotext ; update
        key Escape Escape show_infowindow .infotext
        set info [winfo ismapped .infotext]
    }
    # one key further on: `u`, with no edit made (the keys made no step to take back)
    xschem log_action "# key: u"
    kbd ; ptr ; catch {exec python3 {@RK@} $::env(DISPLAY) run k:u w:300} ; catch {update}
    xschem log_action "# key: Z"
    report [list ended log [xschem get actionlog_filename] keys $::keys net1 $net1 net2 $net2 info $info compat $::cadence_compat end [settings]]
}
after 900 {if {[catch {go} e]} { report [list raised $e $::errorInfo] }}
}
set REPLAYK2327 {
set ::said {}
catch {rename ::ciw_echo ::ciw_echo_ck2327}
proc ::ciw_echo {line {tag {}}} { lappend ::said $line ; return }
proc go {} {
    # where the replaying xschem's own settings already stand at the session's last value: each
    # given by a script as the entry's pick gives it (the variable, then the entry's command)
    set pre {}
    if {[info exists ::prek2327]} {
        foreach {v x} $::prek2327 { set ::$v $x ; catch {uplevel #0 [join [lindex [bar_entry $v] 0] \n]} }
        catch {update} ; set pre [settings]
    }
    set ans {} ; set rc [catch {set ans [replay_action_log_run {@LOG@}]} e]
    catch {update}
    set end [settings]
    # the format back to SPICE for the press (the session's press was made in it), then `Netlist`
    set ::netlist_type spice ; xschem set netlist_type spice
    set net [netlist_press {@REPLAY_SPICE@}]
    report [list ended answer $ans raised $rc stopped [lsearch -all -inline -glob $::said {*STOPPED*}] netlist $net end $end pre $pre]
}
after 900 {if {[catch {go} e]} { report [list raised $e $::errorInfo] }}
}
# a log given again in an xschem with NO display: what stopped, the variables, the engine's answers
set NGREPLAYK2327 {
set ::said {}
catch {rename ::ciw_echo ::ciw_echo_ck2327}
proc ::ciw_echo {line {tag {}}} { lappend ::said $line ; return }
proc go {} {
    set ans {} ; set rc [catch {set ans [replay_action_log_run {@LOG@}]} e]
    set end {}
    foreach v {flat_netlist only_probes sym_txt hide_symbols change_lw draw_crosshair draw_window netlist_show netlist_type show_infowindow} { lappend end $v [val $v] }
    foreach v {change_lw draw_window netlist_type} { lappend end engine:$v [xschem get $v] }
    report [list ended answer $ans raised $rc stopped [lsearch -all -inline -glob $::said {*STOPPED*}] display [info exists ::has_x] end $end]
}
if {[catch {go} e]} { report [list raised $e $::errorInfo] }
}
proc child {script map logdir {nodisplay 0}} {
    set out [file join $::scratch child.out] ; set pr [file join $::scratch child.tcl]
    file delete -force $out
    wfile $pr [string map [concat [list @OUT@ $out @SCRATCH@ $::scratch @RK@ $::RK] $map] "$::COMMONK2327\n$script"]
    set how --nolog ; if {$logdir ne {}} { file delete -force $logdir ; file mkdir $logdir ; set how [list --logdir $logdir] }
    if {$nodisplay} { lappend how --nogui -q }
    set rc [catch {exec timeout 260 [info nameofexecutable] {*}$how --rcfile $::RC --script $pr $::TB >& [file join $::scratch child.log]} e]
    set r nofile
    if {[file exists $out]} { set r [string trim [rbin $out]] }
    if {[lindex $r 0] ne {ended}} {
        puts "note: a second xschem ended otherwise: exit {[string range $e 0 200]} report {[string range $r 0 600]}"
        return [list [lindex $r 0] $r]
    }
    return [list ended [lrange $r 1 end]]
}
# the lines the log holds between the mark of one key and the next mark
proc seg {lines name} {
    set o {} ; set in 0
    foreach l $lines {
        if {[string match {# key: *} $l]} { set in [expr {$l eq "# key: $name"}] ; continue }
        if {$in} { lappend o [string trim $l] }
    }
    return [live $o]
}

# one session with real keys and its two replays. `rows`: the letter of the rows; `pre`: lines
# put before the session's script (the key set); the three lists of keys {name chord setting}:
# before the first `Netlist` press, between the two presses, after them; `older`: 1 where the
# log of before the change is given again too.
proc session_rows {L what pre k1 k2 k3 older} {
    global scratch TB TB0 SESSIONK2327 REPLAYK2327
    set SS [file join $scratch session_$L.spice] ; set RS [file join $scratch replay_$L.spice]
    file delete -force $SS $SS.2 $RS
    put $TB $TB0
    write_rc [file join $scratch sim_s$L]
    set s [child "$pre\nset ::KEYS1 {$k1}\nset ::KEYS2 {$k2}\nset ::KEYS3 {$k3}\n$SESSIONK2327" [list @SESSION_SPICE@ $SS] [file join $scratch logdir_$L]]
    set ok [expr {[lindex $s 0] eq {ended}}]
    if {[lindex $s 0] eq {nokeys}} {
        puts "skip: K2327-${L}1 K2327-${L}2 K2327-${L}3 K2327-${L}4 K2327-${L}5[expr {$older ? " K2327-${L}6 K2327-${L}7 K2327-${L}8" : {}}] the rows with real keys need python3 and the X server's XTEST ([string range [lindex $s 1] 0 120])"
        return
    }
    set s [lindex $s 1]
    set log {} ; set K {} ; set send {} ; set net1 ? ; set net2 ? ; set info ?
    if {$ok} {
        set log [lines_of [rbin [dict get $s log]]]
        set K [dict get $s keys] ; set send [dict get $s end] ; set net1 [dict get $s net1] ; set net2 [dict get $s net2] ; set info [dict get $s info]
    }
    # every key: the keyboard was in its window, the setting went to the next value, the entry
    # is marked, and the log's file holds the setting's line with that value and the entry's command
    set got {} ; set exp {} ; set n 0
    foreach {name chord var} [concat $k1 $k2 $k3 {Escape Escape show_infowindow}] {
        incr n
        if {![dict exists $K $name]} { lappend got [list $name no-key] ; lappend exp [list $name 1 1 1 lines] ; continue }
        set d [dict get $K $name]
        set a [dict get $d after]
        set want [expr {$var eq {show_infowindow} ? 0 : [next_of $var [dict get $d before]]}]
        lappend got [list $name [dict get $d kbd] [expr {$a eq $want}] [dict get $d mark] [seg $log $name]]
        lappend exp [list $name 1 1 [mark_of $var $want] [concat [list "set ::$var $want"] [dict get $d cmd]]]
    }
    check "K2327-${L}1 REAL KEYS, $what: each key, typed with the pointer over the sheet, changes its setting, the entry of the menu bar follows, and the session log's file gains the setting's line with the value the key left and the entry's command where it has one; the Info window's Escape, typed in that window, the same with 0 (the session ended; the keys; each: the keyboard was in the window, the value is the next one, the entry's mark as the value says, the lines)" \
        [list $ok $n $got] [list 1 $n $exp]
    set flat ? ; set subs ?
    if {[file exists $SS]} { set subs [regexp -all -line {^\.subckt} [rbin $SS]] }
    check "K2327-${L}2 WHAT DEPENDS ON THEM IN THE SESSION: the `Netlist` press after the key `:` writes the FLAT netlist (no `.subckt` line though the bench holds a block) and brings no window; the press after the key `A` brings the window that shows the netlist; the Info window is gone after its Escape (the first press; its `.subckt` lines; the second press; the Info window)" \
        [list $net1 $subs $net2 $info] [list {written 0} 0 {written 1} 0]

    set upto {} ; foreach l $log { if {$l eq {# key: Z}} break ; lappend upto $l }
    set LOGF [file join $scratch session_${L}_given_again.log]
    wfile $LOGF [join $upto \n]
    put $TB $TB0
    write_rc [file join $scratch sim_r$L]
    set r [child "$pre\n$REPLAYK2327" [list @LOG@ $LOGF @REPLAY_SPICE@ $RS] {}]
    set rok [expr {[lindex $r 0] eq {ended}}] ; set r [lindex $r 1]
    set rend {} ; set rstop ? ; set rnet ?
    if {$rok} { set rend [dict get $r end] ; set rstop [dict get $r stopped] ; set rnet [dict get $r netlist] }
    check "K2327-${L}3 THAT LOG GIVEN AGAIN IN A FRESH XSCHEM OF THE SAME KEY SET ENDS AS THE SESSION DID: no line stops the replay, and every setting a key changed stands as the session left it: the variable, the entry's mark, and the engine's own value, which one key further on reads (the probes' view, the symbols' texts and details by their keys; the line width, the drawing model and the format by the engine's answer); the sheet is the session's (the replay ended; what stopped; the same end as the session, which is not empty)" \
        [list $rok $rstop [expr {$rend eq $send && $send ne {}}]] [list 1 {} 1]
    if {!($rend eq $send)} { puts "note: K2327-${L}3 the session ended {$send}\nnote: K2327-${L}3 the replay ended  {$rend}" }
    set same ? ; set sz 0
    if {[file exists $SS] && [file exists $RS]} { set same [expr {[rbin $SS] eq [rbin $RS]}] ; set sz [expr {[file size $SS] > 0}] }
    check "K2327-${L}4 THE NETLIST BUTTON AFTER THE REPLAY WRITES THE SESSION'S NETLIST AND SHOWS IT: the file of the session's press after `:` and the file of the same press after the replay hold the same bytes, and the press brings the netlist's window, as the key `A` left it (the replay's press; a file of the session; the same bytes)" \
        [list $rnet $sz $same] [list {written 1} 1 1]

    # the replaying xschem's own settings stand at the session's LAST values before the log is
    # given: a switch would end on the other value, the value ends on the session's
    set pre2 {}
    foreach v {flat_netlist only_probes sym_txt hide_symbols change_lw draw_crosshair draw_window netlist_show netlist_type snap_cursor draw_grid} {
        if {[dict exists $send $v]} { lappend pre2 $v [dict get $send $v] }
    }
    lappend pre2 show_infowindow 1 ;# and the Info window on the screen, which the session's Escape closed
    put $TB $TB0
    set r [child "$pre\nset ::prek2327 {$pre2}\n$REPLAYK2327" [list @LOG@ $LOGF @REPLAY_SPICE@ $RS] {}]
    set rok [expr {[lindex $r 0] eq {ended}}] ; set r [lindex $r 1]
    set rend {} ; set rstop ? ; set rpre {} ; set differs ?
    if {$rok} {
        set rend [dict get $r end] ; set rstop [dict get $r stopped] ; set rpre [dict get $r pre]
        set differs 0
        foreach v {flat_netlist only_probes sym_txt hide_symbols change_lw draw_crosshair draw_window netlist_show netlist_type snap_cursor draw_grid} {
            if {[dict exists $rpre $v] && [dict get $rpre $v] ne [dict get $send $v]} { incr differs }
        }
    }
    check "K2327-${L}5 GIVEN AGAIN WHERE EVERY SETTING ALREADY STOOD AT THE SESSION'S LAST VALUE AND THE INFO WINDOW WAS UP, it ends on the session's values too: a line that only switched would have left each of them at the other value (the replay ended; what stopped; settings that did not stand at the session's value before the log was given; the same end as the session)" \
        [list $rok $rstop $differs [expr {$rend eq $send && $send ne {}}]] [list 1 {} 0 1]
    if {!($rend eq $send)} { puts "note: K2327-${L}5 the session ended {$send}\nnote: K2327-${L}5 the replay ended  {$rend}" }

    if {!$older} { put $TB $TB0 ; return }
    # the same log given again where no display is
    wfile $LOGF [join $upto \n]
    put $TB $TB0
    set r [child $::NGREPLAYK2327 [list @LOG@ $LOGF] {} 1]
    set rok [expr {[lindex $r 0] eq {ended}}] ; set r [lindex $r 1]
    set rend {} ; set rstop ? ; set disp ? ; set want {}
    if {$rok} { set rend [dict get $r end] ; set rstop [dict get $r stopped] ; set disp [dict get $r display] }
    foreach {v x} $rend { if {[dict exists $send $v]} { lappend want $v [dict get $send $v] } }
    check "K2327-${L}7 THAT LOG GIVEN AGAIN WHERE NO DISPLAY IS (a fresh xschem started with --nogui): no line stops the replay, the Info window's line among them, and every setting ends as the session left it: the variable, and the engine's answer for the line width, the drawing model and the format (the replay ended; a display; what stopped; the same end as the session, which is not empty)" \
        [list $rok $disp $rstop [expr {$rend eq $want && $want ne {}}]] [list 1 0 {} 1]
    if {!($rend eq $want)} { puts "note: K2327-${L}7 the session ended {$want}\nnote: K2327-${L}7 the replay ended  {$rend}" }
    # a control: with the command the Info window's entry had before, spelled with `wm`, the
    # replay stops at that line where no display is
    set oldc {if { $show_infowindow != 0 } {wm deiconify .infotext} else {wm withdraw .infotext}}
    set olds {} ; set swapped 0
    foreach l $upto { if {$l eq {infowindow_follows_tick}} { lappend olds $oldc ; incr swapped } else { lappend olds $l } }
    wfile $LOGF [join $olds \n]
    put $TB $TB0
    set r [child $::NGREPLAYK2327 [list @LOG@ $LOGF] {} 1]
    set rok [expr {[lindex $r 0] eq {ended}}] ; set r [lindex $r 1]
    set rstop {} ; if {$rok} { set rstop [dict get $r stopped] }
    check "K2327-${L}8 A CONTROL OF THE ROW ABOVE: the same log with the command that the Info window's entry had before, which names `wm`, stops there where no display is (lines put back to the older command; the replay ended; it stopped)" \
        [list [expr {$swapped > 0}] $rok [expr {[llength $rstop] > 0}]] [list 1 1 1]
    # a log of before the change: the same session's lines without the lines the keys wrote
    set old {} ; set took 0
    foreach name {colon five ctrl-b alt-b underscore alt-x alt-z ctrl-dollar A ctrl-shift-v ctrl-g Escape} {
        foreach l [seg $log $name] { incr took }
    }
    set keep 1
    foreach l $upto {
        if {[string match {# key: *} $l]} { set keep [expr {[lindex $l 2] in {N1 N2 u}}] }
        if {$keep} { lappend old $l }
    }
    wfile $LOGF [join $old \n]
    put $TB $TB0
    set r [child "$pre\n$REPLAYK2327" [list @LOG@ $LOGF @REPLAY_SPICE@ $RS] {}]
    set rok [expr {[lindex $r 0] eq {ended}}] ; set r [lindex $r 1]
    set rstop ? ; set fl ?
    if {$rok} { set rstop [dict get $r stopped] ; set fl [dict get [dict get $r end] flat_netlist] }
    set same ?
    if {[file exists $SS] && [file exists $RS]} { set same [expr {[rbin $SS] eq [rbin $RS]}] }
    check "K2327-${L}6 A LOG OF BEFORE THE CHANGE, AS IT DID: the session's lines without the lines its keys wrote, given again, stop nowhere and leave `Flat netlist` unticked, and the `Netlist` press after it writes the other netlist (the lines of keys taken out are some; the replay ended; what stopped; the setting; the same bytes as the session's)" \
        [list [expr {$took > 0}] $rok $rstop $fl $same] [list 1 1 {} 0 0]
    put $TB $TB0
}

group R {
    if {!$GUI} {
        puts "skip: K2327-R1 K2327-R2 K2327-R3 K2327-R4 K2327-R5 K2327-R6 K2327-R7 K2327-R8 K2327-C1 K2327-C2 K2327-C3 K2327-C4 K2327-C5 there is no display: no real key reaches a sheet (they run on the display arm and with --logdir)"
    } else {
        session_rows R {THE STOCK KEYS IN A FRESH HOME} {} \
            {colon Shift_L+semicolon flat_netlist} \
            {A Shift_L+a netlist_show} \
            {five 5 only_probes ctrl-b Control_L+b sym_txt alt-b Alt_L+b hide_symbols underscore Shift_L+minus change_lw alt-x Alt_L+x draw_crosshair ctrl-dollar Control_L+Shift_L+4 draw_window ctrl-shift-v Control_L+Shift_L+v netlist_type} 1
        # the Cadence key set: a workarea file of this suite that reads the tree's own
        # src/cadence_style_rc, as the workareas' own files do, and keeps this suite's libraries
        set WA [file join $scratch wa_rc]
        wfile $WA "source \[file join {$repo} src cadence_style_rc\]\nset XSCHEM_LIBRARY_DEFS {$::XSCHEM_LIBRARY_DEFS}\nset library_registry_defs_only 1\nset XSCHEM_LIBRARY_PATH {}\nset descend_readonly 0"
        session_rows C {THE CADENCE KEY SET (src/cadence_style_rc)} "set ::launch_library_manager 0\nsource {$WA}\ncatch {destroy .startup_quiz}" \
            {colon Shift_L+semicolon flat_netlist} \
            {A Shift_L+a netlist_show} \
            {five 5 only_probes ctrl-b Control_L+b sym_txt alt-b Alt_L+b hide_symbols underscore Shift_L+minus change_lw alt-z Alt_L+z snap_cursor ctrl-g Control_L+g draw_grid ctrl-shift-v Control_L+Shift_L+v netlist_type} 0
    }
}

# ---------------------------------------------------------------------------------------
# THE WINDOW CARRIES NO MENU BAR (the drawing area alone on the screen). The entry is then
# found in the window's menu widget by its name, and the keys' lines are the lines with the
# bars on. Here by the engine's own command (`xschem fullscreen`, twice) and the engine's key
# entry; group F reaches the state by the real key.
# the texts handed to the log by one key in window w, as they are handed (not trimmed)
proc rawpress {w ks st} {
    set ::spy {} ; set ::spy_on 1
    catch {xschem callback $w 2 300 300 $ks 0 0 $st}
    set ::spy_on 0
    set o {}
    foreach a $::spy { if {![string match -* [lindex $a 0]]} { lappend o [lindex $a 0] } }
    return $o
}
# the keys of the six settings whose value the engine keeps a copy of: keysym, state, setting
set SIX {53 0 only_probes 98 4 sym_txt 98 8 hide_symbols 95 1 change_lw 36 5 draw_window 86 5 netlist_type}
# one press of each of the six in window w, and each back to where it was
proc six {w} {
    set o {}
    foreach {ks st var} $::SIX {
        set v0 [val $var]
        lappend o $var [rawpress $w $ks $st]
        for {set k 0} {$k < 6 && [val $var] ne $v0} {incr k} { rawpress $w $ks $st }
    }
    return $o
}
# the six with the bars on, then with the sheet alone (`xschem fullscreen` twice, with the
# words the window needs), then the bars back: what the window carried and what the log got
proc alone_round {w top fs} {
    catch {update}
    set on [six $w]
    catch {xschem fullscreen {*}$fs} ; catch {update} ; catch {xschem fullscreen {*}$fs} ; catch {update}
    set st [list [val fullscreen] [$top cget -menu]]
    set off [six $w]
    catch {xschem fullscreen {*}$fs} ; catch {update}
    set two 0 ; foreach {var lines} $off { if {[llength $lines] == 2} { incr two } }
    return [list $st [val fullscreen] [expr {$on eq $off}] $two [llength $on]]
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
group W {
    if {!$GUI} {
        puts "skip: K2327-W1 K2327-W2 K2327-W3 K2327-W4 there is no display: no window carries a menu bar and no key reaches a sheet (they run on the display arm and with --logdir)"
    } else {
        fresh ; set ::autosave_backup 0
        foreach b {tk_messageBox ask_save already_open_question} { if {[llength [info commands ::$b]]} { rename ::$b ::${b}_wk2327 } }
        proc ::tk_messageBox {args} { return ok }
        proc ::ask_save {args} { return yes }
        proc ::already_open_question {args} { return ok }
        check "K2327-W1 THE DRAWING AREA ALONE ON THE SCREEN (`xschem fullscreen` twice: the window carries no menu bar): each of the six keys whose setting the engine keeps a copy of hands the log the SAME texts as with the bars on, the setting's line and the entry's command (the state: `fullscreen` and the bar the window carries; `fullscreen` after the third call; the same texts; keys with two lines; settings)" \
            [alone_round .drw . {}] [list {2 {}} 0 1 6 12]
        # a second tab: the tabs share the main window's bar
        set w2 {}
        catch { xschem new_schematic create {} $::TB ; update ; set w2 [xschem get current_win_path] }
        set r [alone_round $w2 . {}]
        catch { xschem new_schematic switch $w2 {} 0 ; xschem set_modify 0 ; xschem new_schematic destroy $w2 {} 0 }
        catch {xschem new_schematic switch .drw {} 0} ; update
        check "K2327-W2 THE SAME IN A SECOND TAB (the second tab is in front; the state; `fullscreen` after; the same texts; keys with two lines; settings)" \
            [list [expr {$w2 ni {{} .drw}}] {*}$r] [list 1 {2 {}} 0 1 6 12]
        # a second window (the tabs off): it has a bar of its own, found by its name too.
        # The pointer does not pick the window in this round (mouse_follows_focus off, put
        # back after it): where the pointer rests on the display is not this suite's to say,
        # and with a second window at full screen over the place of the main window the two
        # windows take the keyboard from each other in turns when the pointer picks (issue
        # 2345). The round then read the main window's state, or stood for minutes, by the
        # size of the main window that the test home remembered.
        set mff [val mouse_follows_focus] ; set ::mouse_follows_focus 0
        set ti [val tabbed_interface] ; set w3 {} ; set top3 {}
        catch {
            set ::tabbed_interface 0 ; setup_tabbed_interface
            xschem new_schematic create {} $::TB ; update
            set w3 [xschem get current_win_path] ; set top3 [xschem get top_path]
        }
        set r {} ; set own {} ; set back {}
        if {$top3 ne {} && [winfo exists $top3]} {
            set own [list [$top3 cget -menu] [winfo exists $top3.menubar]]
            set r [alone_round $w3 $top3 [list $w3]]
            # the bars are back: the bar the second window carries now, and a pick of Edit >
            # `Select all` in that bar while the main window is the one in front (the menu's
            # own -postcommand, then the entry, as a pick runs them): the selection each
            # window has after it
            set back [list [$top3 cget -menu]]
            catch {
                foreach w [list $w3 .drw] { xschem new_schematic switch $w {} 0 ; xschem unselect_all }
                lappend back [pick_in_bar $top3 {Select all}]
                foreach w [list $w3 .drw] { xschem new_schematic switch $w {} 0 ; lappend back [expr {[xschem get lastsel] > 0}] ; xschem unselect_all }
            }
        }
        catch { xschem new_schematic switch $w3 {} 0 ; xschem set_modify 0 ; xschem new_schematic destroy $w3 {} 0 }
        catch {xschem new_schematic switch .drw {} 0} ; update
        catch { set ::tabbed_interface $ti ; setup_tabbed_interface } ; update
        if {$mff ne {(unset)}} { set ::mouse_follows_focus $mff }
        check "K2327-W3 THE SAME IN A SECOND WINDOW, the tabs off (the window is a window of its own with its own bar; the state; `fullscreen` after; the same texts; keys with two lines; settings)" \
            [list [expr {$top3 ne {}}] $own {*}$r] [list 1 [list $top3.menubar 1] {2 {}} 0 1 6 12]
        check "K2327-W4 A SECOND WINDOW THAT CAME BACK FROM THE SHEET ALONE CARRIES ITS OWN BAR, and a pick in that bar is carried out in that window: handed the main window's bar, whose menus make the main window current, Edit > `Select all` picked in the second window selected the MAIN window's sheet (the bar it carries after the third `xschem fullscreen`; the entry was picked; the second window's sheet has a selection after it; the main window's has one)" \
            $back [list $top3.menubar 1 1 0]
        foreach b {tk_messageBox ask_save already_open_question} { catch {rename ::$b {}} ; catch {rename ::${b}_wk2327 ::$b} }
        fresh ; set ::autosave_backup 0
    }
}

# ---------------------------------------------------------------------------------------
# the same state by the REAL key, in a second xschem with the session log on, and that log
# given again in a third
set FSESSIONK2327 "$KEYPROCSK2327\n"
append FSESSIONK2327 {
proc go {} {
    begin
    key bs1 backslash fullscreen
    key bs2 backslash fullscreen
    set alone [list [val fullscreen] [. cget -menu] [winfo exists .menubar]]
    foreach {name chord var} $::KEYS1 { key $name $chord $var }
    key bs3 backslash fullscreen
    set back [list [val fullscreen] [. cget -menu]]
    xschem log_action "# key: N1"
    set net [netlist_files]
    foreach f [lindex $net 0] { file copy -force [file join $::netlist_dir $f] "@NETS@.$f" }
    xschem log_action "# key: Z"
    report [list ended log [xschem get actionlog_filename] keys $::keys alone $alone back $back net $net end [settings]]
}
after 900 {if {[catch {go} e]} { report [list raised $e $::errorInfo] }}
}
set FREPLAYK2327 "$KEYPROCSK2327\n"
append FREPLAYK2327 {
set ::said {}
catch {rename ::ciw_echo ::ciw_echo_ck2327}
proc ::ciw_echo {line {tag {}}} { lappend ::said $line ; return }
proc go {} {
    set ans {} ; set rc [catch {set ans [replay_action_log_run {@LOG@}]} e]
    catch {update}
    set end [settings]
    set fmt [list [xschem get netlist_type] [val netlist_type]]
    set net [netlist_files]
    foreach f [lindex $net 0] { file copy -force [file join $::netlist_dir $f] "@NETS@.$f" }
    report [list ended answer $ans raised $rc stopped [lsearch -all -inline -glob $::said {*STOPPED*}] fmt $fmt net $net end $end]
}
after 900 {if {[catch {go} e]} { report [list raised $e $::errorInfo] }}
}
group F {
    if {!$GUI} {
        puts "skip: K2327-F1 K2327-F2 K2327-F3 K2327-F4 there is no display: no real key reaches a sheet (they run on the display arm and with --logdir)"
    } else {
        set k1 {five 5 only_probes ctrl-b Control_L+b sym_txt alt-b Alt_L+b hide_symbols underscore Shift_L+minus change_lw ctrl-dollar Control_L+Shift_L+4 draw_window ctrl-shift-v Control_L+Shift_L+v netlist_type}
        set SN [file join $scratch session_F.net] ; set RN [file join $scratch replay_F.net]
        foreach f [glob -nocomplain $SN.* $RN.*] { file delete -force $f }
        put $TB $TB0
        write_rc [file join $scratch sim_sF]
        set s [child "set ::KEYS1 {$k1}\n$FSESSIONK2327" [list @NETS@ $SN] [file join $scratch logdir_F]]
        if {[lindex $s 0] eq {nokeys}} {
            puts "skip: K2327-F1 K2327-F2 K2327-F3 K2327-F4 the rows with real keys need python3 and the X server's XTEST ([string range [lindex $s 1] 0 120])"
        } else {
            set ok [expr {[lindex $s 0] eq {ended}}] ; set s [lindex $s 1]
            set log {} ; set K {} ; set send {} ; set alone ? ; set back ? ; set snet ?
            if {$ok} {
                set log [lines_of [rbin [dict get $s log]]]
                set K [dict get $s keys] ; set send [dict get $s end] ; set alone [dict get $s alone] ; set back [dict get $s back] ; set snet [dict get $s net]
            }
            set got {} ; set exp {} ; set n 0
            foreach {name chord var} $k1 {
                incr n
                if {![dict exists $K $name]} { lappend got [list $name no-key] ; lappend exp [list $name 1 1 lines] ; continue }
                set d [dict get $K $name] ; set want [next_of $var [dict get $d before]]
                lappend got [list $name [dict get $d kbd] [expr {[dict get $d after] eq $want}] [seg $log $name]]
                lappend exp [list $name 1 1 [concat [list "set ::$var $want"] [dict get $d cmd]]]
            }
            check "K2327-F1 REAL KEYS WITH THE DRAWING AREA ALONE ON THE SCREEN: the key `\\` typed twice leaves the window with no menu bar, and each of the six keys whose setting the engine keeps a copy of still writes the setting's line AND the command of the setting's entry, which is still there by its name; the key `\\` a third time brings the bar back (the session ended; after two presses: `fullscreen`, the bar the window carries, the menu is there by its name; after the third: `fullscreen`, the bar; the keys; each: the keyboard was in the sheet, the value is the next one, the lines)" \
                [list $ok $alone $back $n $got] [list 1 {2 {} 1} {0 .menubar} $n $exp]
            set vh [file rootname [file tail $TB]].[next_of netlist_type spice]
            check "K2327-F2 WHAT DEPENDS ON IT IN THE SESSION: the `Netlist` press after Ctrl-Shift-V writes the netlist of the format the key left (the files the press wrote, the windows it brought)" \
                $snet [list [list $vh] 0]
            set upto {} ; foreach l $log { if {$l eq {# key: Z}} break ; lappend upto $l }
            set LOGF [file join $scratch session_F_given_again.log]
            wfile $LOGF [join $upto \n]
            put $TB $TB0
            write_rc [file join $scratch sim_rF]
            set r [child $FREPLAYK2327 [list @LOG@ $LOGF @NETS@ $RN] {}]
            set rok [expr {[lindex $r 0] eq {ended}}] ; set r [lindex $r 1]
            set rend {} ; set rstop ? ; set rnet ? ; set fmt ?
            if {$rok} { set rend [dict get $r end] ; set rstop [dict get $r stopped] ; set rnet [dict get $r net] ; set fmt [dict get $r fmt] }
            check "K2327-F3 THAT LOG GIVEN AGAIN IN A FRESH XSCHEM ENDS AS THE SESSION DID, THE ENGINE TOO: no line stops the replay; the engine's format is the session's and is the one the menu shows ticked; every setting stands as the session left it: the variable, the entry's mark and the engine's own value (the replay ended; what stopped; the engine's format and the menu's; the same end as the session, which is not empty)" \
                [list $rok $rstop $fmt [expr {$rend eq $send && $send ne {}}]] [list 1 {} [list [next_of netlist_type spice] [next_of netlist_type spice]] 1]
            if {!($rend eq $send)} { puts "note: K2327-F3 the session ended {$send}\nnote: K2327-F3 the replay ended  {$rend}" }
            set same ?
            if {[file exists $SN.$vh] && [file exists $RN.$vh]} { set same [expr {[rbin $SN.$vh] eq [rbin $RN.$vh] && [file size $SN.$vh] > 0}] }
            check "K2327-F4 THE NETLIST BUTTON AFTER THAT REPLAY WRITES THE FORMAT THE MENU SHOWS TICKED, the session's file byte for byte (the files the press wrote and the windows it brought; the same bytes as the session's file)" \
                [list $rnet $same] [list [list [list $vh] 0] 1]
        }
        put $TB $TB0
    }
}

# ---------------------------------------------------------------------------------------
# the product's own box, answered by a real Return
set BOXK2327 "$KEYPROCSK2327\n"
append BOXK2327 {
catch {rename ::alert_ {}} ; catch {rename ::alert__ck2327 ::alert_}
proc gain {} { set f [open [xschem get actionlog_filename] r] ; seek $f $::n0 ; set t [read $f] ; close $f ; return [lines_of $t] }
# while the box is on the screen (the key's action waits at it)
proc atbox {} {
    if {![winfo exists .alert.b1] && [incr ::boxtries] < 40} { after 250 atbox ; return }
    set up [winfo exists .alert.b1]
    for {set k 0} {$k < 60 && ![string match .alert* [focus]]} {incr k} { catch {update} ; after 50 }
    set in [string match .alert* [focus]]
    if {!$in} { catch {focus -force .alert.b1} ; catch {update} }
    set ::atbox [list $up [val flat_netlist] [gain]]
    set ::kbdbox $in
    after 1500 atend
    catch {exec python3 {@RK@} $::env(DISPLAY) run k:Return}
}
proc atend {} {
    for {set k 0} {$k < 80 && ([winfo exists .alert] || [focus] ne {.drw})} {incr k} { catch {update} ; after 50 }
    lassign [bar_entry flat_netlist] cmd on lab
    report [list ended box $::atbox kbdbox $::kbdbox gone [expr {![winfo exists .alert]}] focus [focus] flat [val flat_netlist] mark $on lines [gain] cmd $cmd]
}
proc go {} {
    begin
    kbd ; ptr
    set ::n0 [file size [xschem get actionlog_filename]]
    after 1500 atbox
    catch {exec python3 {@RK@} $::env(DISPLAY) run k:Shift_L+semicolon}
}
after 900 {if {[catch {go} e]} { report [list raised $e $::errorInfo] }}
}
group B {
    if {!$GUI} {
        puts "skip: K2327-B1 there is no display: no box and no real key (it runs on the display arm and with --logdir)"
    } else {
        put $TB $TB0
        write_rc [file join $scratch sim_sB]
        set s [child $BOXK2327 {} [file join $scratch logdir_B]]
        if {[lindex $s 0] eq {nokeys}} {
            puts "skip: K2327-B1 the row with real keys needs python3 and the X server's XTEST ([string range [lindex $s 1] 0 120])"
        } else {
            set ok [expr {[lindex $s 0] eq {ended}}] ; set s [lindex $s 1]
            set got [list $ok] ; set cmd {}
            if {$ok} {
                set cmd [dict get $s cmd]
                lappend got [dict get $s box] [dict get $s gone] [dict get $s focus] [dict get $s flat] [dict get $s mark] [dict get $s lines]
                if {![dict get $s kbdbox]} { puts "note: K2327-B1 the keyboard did not come to the box by itself: it was put there before the Return" }
            }
            check "K2327-B1 THE KEY `:` WITH THE PRODUCT'S OWN BOX, ANSWERED BY A REAL RETURN: while the box `enabling flat netlist` is on the screen the setting has not changed and the log has no line of the key; after the Return the box is gone, the keyboard is back in the sheet, `Flat netlist` is ticked and the log's file holds the setting's line and the entry's command (the session ended; at the box: it is up, the setting, the lines; then: the box gone, where the keyboard is, the setting, the entry's mark, the lines)" \
                $got [list 1 {1 0 {}} 1 .drw 1 1 [concat [list {set ::flat_netlist 1}] $cmd]]
        }
        put $TB $TB0
    }
}

# ---------------------------------------------------------------------------------------
# THE COMMAND PALETTE IS A DOOR OF THE HAND. The palette's door finds a setting of the menu bar
# by what the entry's command changed (no table of entries here or there), and writes a line of
# the bar's entry only where the session ran it: the setting's line alone where the bar's entry
# has no command, what a pick writes where the palette's command is the bar entry's, and
# nothing in every other case (the palette's command writes what it writes).
set PALK2327 "$KEYPROCSK2327\n"
append PALK2327 {
# the palette by REAL keys: Ctrl-Shift-P, the entry's words typed, Return where the row in
# front is the entry asked for
proc pal {name words id var} {
    xschem log_action "# key: $name"
    set b [val $var] ; set kb [kbd] ; ptr
    catch {exec python3 {@RK@} $::env(DISPLAY) run k:Control_L+Shift_L+p}
    for {set k 0} {$k < 100 && !([winfo exists .cmd_palette.q] && [focus] eq {.cmd_palette.q})} {incr k} { after 50 ; catch {update} }
    set up [expr {[winfo exists .cmd_palette.q] && [focus] eq {.cmd_palette.q}}]
    catch {exec python3 {@RK@} $::env(DISPLAY) run t:$words w:200}
    for {set k 0} {$k < 80} {incr k} { catch {update} ; if {[info exists ::palette_query] && $::palette_query eq $words} break ; after 50 }
    catch {update}
    set rows {} ; catch {set rows $::palette_rows}
    set front {} ; catch {set front [dict get [lindex $rows 0] id]}
    if {$front eq $id} { catch {exec python3 {@RK@} $::env(DISPLAY) run k:Return} } else { catch {destroy .cmd_palette} }
    for {set k 0} {$k < 120 && ($var eq {} ? [winfo exists .cmd_palette] : [val $var] eq $b)} {incr k} { after 50 ; catch {update} }
    after 300 ; catch {update}
    set cmd {} ; catch {set cmd [lines_of [dict get [lindex $rows 0] command]]}
    lappend ::keys $name [list var $var before $b after [val $var] kbd $kb palette $up front $front mark [lindex [bar_entry $var] 1] cmd $cmd ecmd [lindex [bar_entry $var] 0]]
}
# a REAL Escape for the file chooser that an entry's command raises and waits in: asked for
# BEFORE the entry is run, it looks for the chooser until it is on the screen
proc leave_chooser {{n 0}} {
    if {[winfo exists .load] && [winfo ismapped .load]} {
        lappend ::chooser up
        catch {exec python3 {@RK@} $::env(DISPLAY) run w:300 k:Escape}
        after 1500 { if {[winfo exists .load]} { lappend ::chooser closed-by-the-script ; catch {destroy .load} } }
    } elseif {$n < 300} { after 200 [list leave_chooser [incr n]] }
}
# the palette's own road with a row of this suite's own in front (no key: the rows above have
# the keys): the entry's command is run by palette_run, as a Return in the palette runs it
proc door {name script} {
    xschem log_action "# key: $name"
    catch {destroy .cmd_palette}
    catch {command_palette} ; catch {update}
    set ::palette_rows [list [dict create id k2327.own command $script]]
    catch {.cmd_palette.l selection clear 0 end ; .cmd_palette.l selection set 0}
    set rc [catch {palette_run} e] ; catch {update}
    lappend ::keys $name [list raised $rc palette [winfo exists .cmd_palette] netlist_show [val netlist_show] netlist_type [val netlist_type] sheet [file tail [xschem get schname]] given [val k2327_given]]
}
# a pick of the entry that shows the setting, as the menu makes it
proc pick {name var} {
    xschem log_action "# key: $name"
    set b [val $var] ; set did 0
    set q [list .menubar]
    while {[llength $q] && !$did} {
        set m [lindex $q 0] ; set q [lrange $q 1 end]
        set n [$m index end] ; if {$n eq {none}} continue
        for {set i 0} {$i <= $n} {incr i} {
            set ty [$m type $i]
            if {$ty eq {cascade}} { set sm [$m entrycget $i -menu] ; if {$sm ne {} && [winfo exists $sm]} { lappend q $sm } ; continue }
            if {$ty ne {checkbutton} || [string trimleft [$m entrycget $i -variable] :] ne $var} continue
            catch {$m invoke $i} ; catch {update} ; set did 1 ; break
        }
    }
    lappend ::keys $name [list var $var before $b after [val $var] picked $did]
}
proc pset {} { set o {} ; foreach {n w i v c l p} $::PAL { lappend o $v [val $v] mark:$v [lindex [bar_entry $v] 1] } ; return $o }
}
set PSESSIONK2327 $PALK2327
append PSESSIONK2327 {
proc go {} {
    begin
    foreach {n w i v c l p} $::PAL { pal p1-$n $w $i $v }
    xschem log_action "# key: Z1"
    set end1 [pset]
    set net [netlist_files]
    foreach {n w i v c l p} $::PAL { pal p2-$n $w $i $v ; pick k1-$n $v ; pick k2-$n $v }
    pal ctl {toggle pixmap drawing} view.toggle_draw_pixmap {}
    # the compare entry with a selection on the sheet; then the lines it left given again, the
    # tick as it was before the entry and the same selection on the sheet
    set LOG [xschem get actionlog_filename]
    xschem select_all ; catch {update}
    set s0 [xschem get lastsel] ; set t0 [val compare_sch] ; set n0 [file size $LOG]
    set ::chooser {} ; leave_chooser
    pal cmp {set schematic to compare} hilight.set_schematic_to_compare_and_compare_with compare_sch
    set s1 [xschem get lastsel]
    set f [open $LOG r] ; seek $f $n0 ; set g [read $f] ; close $f
    set f [open {@SCRATCH@/cmp_given_again.log} w] ; puts -nonewline $f $g ; close $f
    xschem log_action "# key: cmp-given"
    set ::compare_sch $t0 ; xschem select_all ; catch {update}
    set s2 [xschem get lastsel]
    set rc [catch {replay_action_log_run {@SCRATCH@/cmp_given_again.log}} e] ; catch {update}
    lappend ::keys cmp-given [list raised $rc tick [val compare_sch] s0 $s0 s1 $s1 s2 $s2 s3 [xschem get lastsel] chooser $::chooser]
    set ::compare_sch $t0 ; xschem unselect_all ; catch {update}
    # rows of this suite's own: a command that is the text of the `VHDL netlist` entry's; a
    # command that flips `Show netlist after netlist command` and no more; the same and
    # another sheet in front after it; the same and a log given again
    set t1 [val netlist_type]
    set q [list .menubar] ; set same {}
    while {[llength $q] && $same eq {}} {
        set m [lindex $q 0] ; set q [lrange $q 1 end]
        set n [$m index end] ; if {$n eq {none}} continue
        for {set i 0} {$i <= $n} {incr i} {
            set ty [$m type $i]
            if {$ty eq {cascade}} { set sm [$m entrycget $i -menu] ; if {$sm ne {} && [winfo exists $sm]} { lappend q $sm } ; continue }
            if {$ty eq {radiobutton} && [string trimleft [$m entrycget $i -variable] :] eq {netlist_type} && [$m entrycget $i -value] eq {vhdl}} { set same [$m entrycget $i -command] ; break }
        }
    }
    door d-same $same
    xschem log_action "# key: back"
    catch {xschem set netlist_type $t1} ; catch {xschem set_modify 0}
    door d-ctl {set ::netlist_show [expr {!$::netlist_show}]}
    door d-sheet {set ::netlist_show [expr {!$::netlist_show}] ; xschem load {@SCRATCH@/blk.sch}}
    xschem log_action "# key: back"
    catch {xschem load {@SCRATCH@/tb.sch}} ; catch {update}
    door d-replay {set ::netlist_show [expr {!$::netlist_show}] ; replay_action_log_run {@SCRATCH@/door_given_again.log}}
    xschem log_action "# key: Z"
    report [list ended log $LOG keys $::keys end1 $end1 net $net vh [lines_of $same] t1 $t1]
}
after 900 {if {[catch {go} e]} { report [list raised $e $::errorInfo] }}
}
set PREPLAYK2327 $PALK2327
append PREPLAYK2327 {
set ::said {}
catch {rename ::ciw_echo ::ciw_echo_ck2327}
proc ::ciw_echo {line {tag {}}} { lappend ::said $line ; return }
# the file the switch of the tip of the day is saved in, as it reads
proc quizfile {} {
    set p [file join $::USER_CONF_DIR startup_quiz]
    if {![file exists $p]} { return nofile }
    set f [open $p r] ; set t [string trim [read $f]] ; close $f
    return $t
}
proc go {} {
    set q0 [quizfile]
    set ans {} ; set rc [catch {set ans [replay_action_log_run {@LOG@}]} e]
    catch {update}
    set end [pset]
    set quiz [list $q0 [quizfile]]
    set net [netlist_files]
    # this xschem has no session log: the palette's road for a command that flips `Show
    # netlist after netlist command`, and what the Command window is handed
    set n0 [llength $::said] ; set b [val netlist_show]
    door d-nolog {set ::netlist_show [expr {!$::netlist_show}]}
    set nolog [list [xschem get actionlog_filename] [expr {[val netlist_show] ne $b}] [lsearch -all -inline -glob [lrange $::said $n0 end] {set ::*}]]
    report [list ended answer $ans raised $rc stopped [lsearch -all -inline -glob $::said {*STOPPED*}] end $end net $net nolog $nolog quiz $quiz]
}
after 900 {if {[catch {go} e]} { report [list raised $e $::errorInfo] }}
}
proc dget {d k} { if {![catch {dict get $d $k} v]} { return $v } ; return ? }
# which of the three a palette entry is, from the two commands as the xschem had them
proc class_of {cmd ecmd} { expr {$ecmd eq {} ? {i} : ($ecmd eq $cmd ? {ii} : {iii})} }
group P {
    if {!$GUI} {
        puts "skip: K2327-P1 K2327-P2 K2327-P3 K2327-P4 K2327-P5 there is no display: no palette and no real key (they run on the display arm and with --logdir)"
    } else {
        # the entries of the palette that change a setting of the bar: name, the words typed,
        # the row asked for, the setting; then which of the three the entry is (`i` the bar's
        # entry has no command, `ii` the palette's command is the bar entry's, `iii` it is
        # another one), the lines its press must leave beside comments (@V@: the value the
        # press left), and whether those are the lines of a pick of the bar's entry
        set PAL {shownet {toggle show netlist} view.toggle_show_netlist netlist_show i {{set ::netlist_show @V@}} 1
                 stretch {toggle wire stretching} edit.toggle_stretch enable_stretch iii {{xschem set enable_stretch @V@}} 1
                 dim {dim unselected objects} view.toggle_selection_dim selection_dim iii {{xschem set selection_dim @V@}} 1
                 ortho {toggle orthogonal wiring} edit.toggle_orthogonal_wiring orthogonal_wiring iii {{xschem set orthogonal_wiring @V@}} 1
                 tip {toggle tip of the day at} help.tip_of_the_day_startup startup_quiz iii {} 0}
        put $TB $TB0
        write_rc [file join $scratch sim_sP]
        wfile [file join $scratch door_given_again.log] "set ::k2327_given 1"
        set s [child "set ::PAL {$PAL}\n$PSESSIONK2327" {} [file join $scratch logdir_P]]
        if {[lindex $s 0] eq {nokeys}} {
            puts "skip: K2327-P1 K2327-P2 K2327-P3 K2327-P4 K2327-P5 the rows with real keys need python3 and the X server's XTEST ([string range [lindex $s 1] 0 120])"
        } else {
            set ok [expr {[lindex $s 0] eq {ended}}] ; set s [lindex $s 1]
            set log {} ; set K {} ; set end1 {} ; set snet ?
            if {$ok} { set log [lines_of [rbin [dict get $s log]]] ; set K [dict get $s keys] ; set end1 [dict get $s end1] ; set snet [dict get $s net] }
            set got {} ; set exp {} ; set n 0
            foreach {name w id var class lines aspick} $PAL {
                incr n
                if {![dict exists $K p1-$name] || ![dict exists $K p2-$name] || ![dict exists $K k1-$name] || ![dict exists $K k2-$name]} { lappend got [list $name no-press] ; lappend exp [list $name ok] ; continue }
                set d1 [dict get $K p1-$name] ; set d2 [dict get $K p2-$name]
                set a [seg $log p1-$name] ; set b [seg $log p2-$name]
                set v1 [dict get $d1 after] ; set v2 [dict get $d2 after]
                lappend got [list $name [dict get $d1 palette] [dict get $d1 front] [expr {$v1 eq [next_of $var [dict get $d1 before]]}] [dict get $d1 mark] \
                                 [expr {$v2 eq [dict get $d1 before]}] [dict get [dict get $K k1-$name] picked] \
                                 [class_of [dget $d1 cmd] [dget $d1 ecmd]] $a $b [expr {$a eq [seg $log k1-$name] && $b eq [seg $log k2-$name]}]]
                lappend exp [list $name 1 $id 1 [mark_of $var [next_of $var [dict get $d1 before]]] 1 1 \
                                 $class [string map [list @V@ $v1] $lines] [string map [list @V@ $v2] $lines] $aspick]
                puts "note: K2327-P1 $name: the palette's command {[dget $d1 cmd]}, the bar entry's {[dget $d1 ecmd]}; the palette wrote {$a} and back {$b}; the pick {[seg $log k1-$name]} and back {[seg $log k2-$name]}"
            }
            set ctl ? ; if {$ok} { set ctl [llength [lsearch -all -glob [seg $log ctl] {set ::*}]] }
            check "K2327-P1 THE COMMAND PALETTE, REAL KEYS (Ctrl-Shift-P, the entry's words typed, Return): each entry that changes a setting of the menu bar changes it and the entry of the bar follows; the session log's file gains the setting's line alone where the bar's entry has no command (`Toggle show netlist window`), and where the palette's command is not the bar entry's it gains what that command writes itself and no line of the bar's entry: the engine's own line, which carries the value (wire stretching, the dimming, orthogonal wiring), or a comment alone (the tip of the day at startup, where a pick of the bar's entry writes two lines) (the session ended; the entries; each: the palette had the keyboard, the row in front, the value is the next one, the entry's mark, the second press put it back, the entry was picked, which of the three the two commands make it, the lines of the first press beside comments, of the press back, whether they are the pick's; an entry that changes no setting of the bar writes no setting's line)" \
                [list $ok $n $got $ctl] [list 1 $n $exp 0]
            set upto {} ; foreach l $log { if {$l eq {# key: Z1}} break ; lappend upto $l }
            set LOGF [file join $scratch session_P_given_again.log]
            wfile $LOGF [join $upto \n]
            put $TB $TB0
            write_rc [file join $scratch sim_rP]
            set r [child "set ::PAL {$PAL}\n$PREPLAYK2327" [list @LOG@ $LOGF] {}]
            set rok [expr {[lindex $r 0] eq {ended}}] ; set r [lindex $r 1]
            set rend {} ; set rstop ? ; set rnet ?
            if {$rok} { set rend [dict get $r end] ; set rstop [dict get $r stopped] ; set rnet [dict get $r net] }
            # what the replay must end with: the session's value where the palette's press left
            # a line, the value before the press where it left none
            set want {}
            foreach {name w id var class lines aspick} $PAL {
                if {$lines ne {}} { set v [dget $end1 $var] } else { set v [dget [dget $K p1-$name] before] }
                lappend want $var $v mark:$var [mark_of $var $v]
            }
            check "K2327-P2 THAT LOG GIVEN AGAIN IN A FRESH XSCHEM: no line stops the replay; each setting whose line the palette's press left, and its entry's mark, are the session's; the switch of the tip of the day, for which the palette's entry leaves no line, is as the replaying xschem had it, and the file it is saved in is not written; and the `Netlist` press brings the netlist's window as it did in the session after `Toggle show netlist window` (the replay ended; what stopped; the settings are those, which are some; the saved switch reads after the replay as before it; the windows the press brought in the session and after the replay)" \
                [list $rok $rstop [expr {$rend eq $want && $rend ne {}}] [expr {[lindex [dget $r quiz] 0] eq [lindex [dget $r quiz] 1]}] [lindex $snet 1] [lindex $rnet 1]] [list 1 {} 1 1 1 1]
            if {[lindex [dget $r quiz] 0] ne [lindex [dget $r quiz] 1]} { puts "note: K2327-P2 the saved switch read {[lindex [dget $r quiz] 0]} before the replay and {[lindex [dget $r quiz] 1]} after it" }
            if {!($rend eq $want)} { puts "note: K2327-P2 the replay must end at {$want}\nnote: K2327-P2 the replay ended      {$rend}" }
            set c [dget $K cmp] ; set cg [dget $K cmp-given]
            if {[lsearch -exact [dget $cg chooser] closed-by-the-script] >= 0} { puts "note: K2327-P3 the file chooser did not go at the real Escape: the script closed it" }
            check "K2327-P3 A PALETTE ENTRY WHOSE COMMAND IS NOT THE BAR ENTRY'S (`Set schematic to compare and compare with`, real keys, a selection on the sheet, the file chooser it raises left by a real Escape): Highlight > `Compare schematics` is ticked, the selection stays, and the session log's file gains the compare's OWN lines (issue 2364: the file the compare was made with, here the sheet's own, and the tick) and not the bar entry's command, which lets the selection go and which the session never ran; what the entry left, given again with the same selection on the sheet, leaves the selection and sets the tick (the row in front; which of the three; the tick before, after; the entry's mark; something was selected; as much after the entry; the lines gained beside comments; given again: raised; the tick; as much selected after as before)" \
                [list [dget $c front] [class_of [dget $c cmd] [dget $c ecmd]] [dget $c before] [dget $c after] [dget $c mark] [expr {[dget $cg s0] > 0}] [expr {[dget $cg s1] eq [dget $cg s0]}] [seg $log cmp] \
                      [dget $cg raised] [dget $cg tick] [expr {[dget $cg s3] eq [dget $cg s2] && [dget $cg s2] eq [dget $cg s0]}]] \
                [list hilight.set_schematic_to_compare_and_compare_with iii 0 1 1 1 1 [list [list xschem compare_schematics $TB] {set compare_sch 1}] 0 1 1]
            set vh [dget $s vh]
            check "K2327-P4 WHERE THE PALETTE'S COMMAND IS THE BAR ENTRY'S COMMAND, THE SAME TEXT, THE DOOR WRITES WHAT A PICK OF THE ENTRY WRITES (a row of this suite's own in the palette's table of its xschem, its command the text of Options > Netlist format > `VHDL netlist`'s, run by the palette's own proc): the setting's line and the entry's command, which the session ran (the entry has a command; the format before and after; the lines gained beside comments)" \
                [list [expr {$vh ni {{} ?}}] [dget $s t1] [dget [dget $K d-same] netlist_type] [seg $log d-same]] \
                [list 1 spice vhdl [list {set ::netlist_type vhdl} {*}$vh]]
            ## issue 2359: the palette writes the entry's own command where nothing else says what it
            ## did, and the commands of these rows begin with the setting's name. The setting's line,
            ## which this row is about, is the one with the value alone behind it (one character).
            set dn {} ; foreach name {d-ctl d-sheet d-replay} { lappend dn [lsearch -all -inline -glob [seg $log $name] {set ::netlist_show ?}] }
            set v0 [dget [dget $K d-same] netlist_show] ; set v1 [dget [dget $K d-ctl] netlist_show]
            set v2 [dget [dget $K d-sheet] netlist_show] ; set v3 [dget [dget $K d-replay] netlist_show]
            check "K2327-P5 WHERE THE PALETTE'S DOOR WRITES NOTHING (rows of this suite's own, each a command that flips `Show netlist after netlist command`, run by the palette's own proc): the command alone leaves the setting's line (the control); with another sheet in front after the command, and after a command that gave a log again, the door writes no line of the setting; and in an xschem with no session log no line is handed to the Command window either (each command flipped the setting; the setting's lines after each of the three; the sheet in front after the second; the log was given again in the third; with no session log: the log's file, the setting flipped, the lines handed over)" \
                [list [expr {$v1 ne $v0}] [expr {$v2 ne $v1}] [expr {$v3 ne $v2}] $dn [dget [dget $K d-sheet] sheet] [dget [dget $K d-replay] given] [dget $r nolog]] \
                [list 1 1 1 [list [list "set ::netlist_show $v1"] {} {}] blk.sch 1 [list {} 1 {}]]
        }
        put $TB $TB0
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
