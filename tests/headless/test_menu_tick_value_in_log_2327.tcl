# test_menu_tick_value_in_log_2327.tcl -- issue 2327 (doc/claude/issues/2327-*.md).
#
# THE SESSION LOG HOLDS THE VALUE OF A TICKED OR RADIO ENTRY OF A WINDOW'S MENU BAR, AND NO
# LINE OF TK'S OWN DIALOGS. Tk sets a ticked or radio entry's variable inside `invoke`; the
# wrapper of every menu pick (menu_invoke_logged, src/action_registry.tcl) wrote the entry's
# command alone, or nothing where the entry has none, so a log given again ended with other
# settings than the session and the netlist written next was another one. And a pick in the
# `Files of type:` or `Directory:` menu of Tk's file chooser wrote that menu's own command,
# which stopped a replay typed in the Command window.
#
#   S2327-U*  every arm: what counts as a menu or a command of Tk's own; such a pick hands the
#             log nothing; a pick of a command entry writes what it wrote
#   S2327-S*  a display: a window of this suite's own with a menu bar; what the wrapper hands
#             the log for each kind of entry (no command, a command that reads the setting, a
#             radio entry, a command that puts the value back, a command that raises, a name
#             with a space, the copy of the menu bar that Tk shows), and what it leaves as it
#             was (a command entry, a pop-up menu, an option menu)
#   S2327-M*  a display: the menus that are built (the main window's), asked one by one: none
#             is taken for a menu of Tk's own
#   S2327-P*  the entry Highlight > `View only Probes`: the engine's command with no word (the
#             switch, as before) and with 0 or 1 (every arm); on a display the entry, which
#             gives its tick, and the key 5, which writes what the entry's pick writes
#   S2327-L*  a display: a session in a second xschem with the session log on, the picks made
#             in the main window's own menu bar (`<menu> invoke <index>`), the lines read from
#             the log's file; then that log given again in a third, fresh xschem: the settings
#             at its end, the netlist written by the Netlist button, compared with the
#             session's; the same log given again where the settings stood at the other value;
#             a log of before the change given again
#   S2327-I*  that session: a pick made while another entry's form waits (a tick, a second
#             entry's form left before and after the first's, a pick inside a pick inside a
#             pick): each entry's line is in the log once; and a start made by a toolbar
#             button after such a tick has its line before the line of the entry that waits
#   S2327-W*  a display and the session log (--logdir): a ticked entry of the ASE-L window's
#             menu bar and one of the Waveforms window's, picked, picked back, their lines
#             given again; the Waveforms window's axis menu, which is under no bar
#
# Seen red on the code before the cure: doc/claude/left_1915_batch/receipts/R15-S-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name menu_tick_2327
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
set ::autosave_backup 0

proc put {file text} { set f [open $file w] ; fconfigure $f -translation binary ; puts -nonewline $f $text ; close $f }
proc lines_of {text} {
    set o {}
    foreach l [split [string trim $text] \n] { if {[string trim $l] ne {}} { lappend o $l } }
    return $o
}
proc live {lines} {
    set o {}
    foreach l $lines { if {[string index $l 0] ne {#}} { lappend o $l } }
    return $o
}

# what `xschem log_action` is handed, kept here while ::spy_on is 1 (the stand-in answers
# `-emitted` with ::spy_emitted and writes nothing)
set ::spy {} ; set ::spy_on 0 ; set ::spy_emitted 0
rename ::xschem ::xschem_was2327
proc ::xschem {args} {
    if {$::spy_on && [lindex $args 0] eq {log_action}} {
        lappend ::spy [lrange $args 1 end]
        if {[lindex $args 1] eq {-emitted}} { return $::spy_emitted }
        return
    }
    return [uplevel 1 [list ::xschem_was2327 {*}$args]]
}
# one pick under the spy: what was handed to the log, the flags left out
proc spied {script} {
    set ::spy {} ; set ::spy_on 1
    set rc [catch {uplevel #0 $script} e]
    set ::spy_on 0
    set o {}
    foreach a $::spy { if {[lindex $a 0] ni {-reset -emitted}} { lappend o [lindex $a 0] } }
    return [list $rc $o [expr {[lsearch -exact $::spy -reset] >= 0}]]
}

# a stand-in for a menu's own command: one entry, whose command is ::r_cmd
proc ::real2327 {sub args} {
    switch -- $sub {
        entrycget { if {[lindex $args 1] eq {-command}} { return $::r_cmd } ; return {} }
        type { return command }
        invoke { incr ::r_invoked ; return [uplevel #0 $::r_cmd] }
        default { return {} }
    }
}

group U {
    set got {}
    foreach {w cmd} {
        .m {::tk::dialog::file::SetFilter .__tk_filedialog {{All files (*)} *}}
        .m {tk::dialog::file::SetFilter .__tk_filedialog {{All files (*)} *}}
        .m {set ::tk::dialog::file::__tk_filedialog(selectPath) /home}
        .m {  set   ::tk::dialog::file::__tk_choosedir(selectPath) /home}
        .__tk_filedialog.contents.f2.menu.m {anything}
        .__tk_choosedir.contents.f1.menu.menu {}
        .m {xschem set flat_netlist 1}
        .m {set ::flat_netlist 1}
        .m {tkwait window .x}
        .m {tk_messageBox -message x}
        .m {set ::tkfoo::bar 1}
        .m {ase::ui::set_plot_after_sim .ase4 0}
        .menubar.tk_ {xschem redraw}
        .m {}
    } { lappend got [::menu_pick_is_tks $w $cmd] }
    check "S2327-U1 WHAT IS TK'S OWN: a command that begins with ::tk::, tk:: or `set ::tk::`, and a menu whose path holds `.__tk_`, are Tk's own; a command of the tree's, a command that only begins with the letters tk, and an entry with no command are not (the answer for each of the fourteen)" \
        $got {1 1 1 1 1 1 0 0 0 0 0 0 0 0}
}

group U {
    set ::r_invoked 0 ; set ::t2327_u 0
    set ::r_cmd {::tk::dialog::file::SetFilter2327 x}
    # with no display there is no Tk: the namespace is made for this row and taken away after it
    set had_tk [namespace exists ::tk]
    namespace eval ::tk::dialog::file {}
    proc ::tk::dialog::file::SetFilter2327 {args} { incr ::t2327_u }
    set a [spied {::menu_invoke_logged .m ::real2327 invoke 0}]
    set ::r_cmd {set ::tk::dialog::file::t2327(selectPath) /nowhere}
    set b [spied {::menu_invoke_logged .m ::real2327 invoke 0}]
    set ::r_cmd {incr ::t2327_u}
    set c [spied {::menu_invoke_logged .__tk_filedialog.contents.f2.menu.m ::real2327 invoke 0}]
    check "S2327-U2 A PICK IN A MENU OF TK'S OWN HANDS THE LOG NOTHING AND IS CARRIED OUT: a command that begins ::tk::, one that begins `set ::tk::`, and a command of any kind in a menu under `.__tk_filedialog` (for each: raised, what the log was handed, whether the pick's start was noted; then how often the stand-in was invoked and the commands' own marks)" \
        [list $a $b $c $::r_invoked $::t2327_u [info exists ::tk::dialog::file::t2327(selectPath)]] \
        [list {0 {} 0} {0 {} 0} {0 {} 0} 3 2 1]
    catch {rename ::tk::dialog::file::SetFilter2327 {}} ; catch {unset ::tk::dialog::file::t2327}
    if {!$had_tk} { namespace delete ::tk }

    set ::r_cmd {incr ::t2327_u}
    set a [spied {::menu_invoke_logged .m ::real2327 invoke 0}]
    set ::r_cmd {error {no such thing}}
    set b [spied {::menu_invoke_logged .m ::real2327 invoke 0}]
    check "S2327-U3 A COMMAND ENTRY WRITES WHAT IT WROTE: its command after the pick; `# failed:` and the command where the pick raised (for each: raised, what the log was handed, whether the pick's start was noted)" \
        [list $a $b] [list {0 {{incr ::t2327_u}} 1} {1 {{# failed: error {no such thing}}} 1}]
}

group U {
    # A PICK MADE INSIDE ANOTHER PICK: what the wrapper asks of the log's one flag, in order.
    # ::menu_pick_depth is the count of picks under way; the stand-in answers `-emitted` with
    # ::spy_emitted, so "the pick around this one had its line already" is ::spy_emitted 1.
    proc flags_of {depth emitted} {
        set was $::menu_pick_depth ; set ::menu_pick_depth $depth ; set ::spy_emitted $emitted
        set ::spy {} ; set ::spy_on 1
        set rc [catch {::menu_invoke_logged .m ::real2327 invoke 0} e]
        set ::spy_on 0 ; set ::spy_emitted 0
        set o {} ; foreach a $::spy { lappend o [expr {[lindex $a 0] eq {-reset} && [llength $a] > 1 ? $a : [lindex $a 0]}] }
        set d $::menu_pick_depth ; set ::menu_pick_depth $was
        return [list $rc $o $d]
    }
    set ::r_cmd {incr ::t2327_u}
    set a [flags_of 0 0] ; set b [flags_of 1 0] ; set c [flags_of 1 1] ; set d [flags_of 2 0]
    set ::r_cmd {error {no such thing}}
    set e [flags_of 1 0]
    check "S2327-U5 A PICK INSIDE ANOTHER PICK PUTS THE FLAG BACK: a pick inside no other clears the flag, asks it after the pick and writes its line, as before; a pick inside another first asks what the flag says for the pick around it and at its end puts that back: cleared again where that pick had no line yet (so it still writes its own; by `-reset inside`, which does not say that a door's command begins), raised with no line written where it had one (so no second one follows); the same two picks deep; and a pick that raises puts it back too. The count of picks under way is what it was after each (for each: raised, what the log was asked and handed in order, the count after)" \
        [list $a $b $c $d $e] \
        [list {0 {-reset -emitted {incr ::t2327_u}} 0} \
              {0 {-emitted -reset -emitted {incr ::t2327_u} {-reset inside}} 1} \
              {0 {-emitted -reset -emitted -nothing} 1} \
              {0 {-emitted -reset -emitted {incr ::t2327_u} {-reset inside}} 2} \
              {1 {-emitted -reset -emitted {# failed: error {no such thing}} {-reset inside}} 1}]
}

group U {
    # a setting's line names a variable; a variable in a namespace that a fresh xschem does not
    # have would stop a replay there (`parent namespace doesn't exist`)
    set ns {} ; set n 0
    foreach f {xschem.tcl ase_window.tcl wave_viewer.tcl} {
        set t [rbin [file join $repo src $f]]
        foreach {all q} [regexp -all -inline {add (?:checkbutton|radiobutton)[^\n]*(?:\\\n[^\n]*)*?-variable\s+(\S+)} $t] {
            incr n
            if {[regexp {^(?:::)?((?:\w+::)+)\w} $q -> space]} { lappend ns ::[string trimright $space :] }
        }
    }
    set ns [lsort -unique $ns] ; set gone {}
    foreach s $ns { if {![namespace exists $s]} { lappend gone $s } }
    puts "note: S2327-U4 read $n ticked or radio entries of the three windows' menus in the tree's text; their variables' namespaces: $ns"
    check "S2327-U4 THE SETTING'S LINE CAN BE CARRIED OUT IN A FRESH XSCHEM: every namespace that holds a variable of a ticked or radio menu entry of the main, the ASE-L and the Waveforms window (the entries read from the tree's text) is there in an xschem that has opened none of those windows (entries were read; namespaces were found; the ones that are not there)" \
        [list [expr {$n > 0}] [expr {[llength $ns] > 0}] $gone] [list 1 1 {}]
}

group S {
    if {!$GUI} {
        puts "skip: S2327-S1 S2327-S2 S2327-S3 S2327-S4 S2327-S5 S2327-S6 S2327-S7 S2327-S8 S2327-S9 S2327-M1 there is no display: no menu is built (they run on the display arm and with --logdir)"
    } else {
        catch {destroy .t2327}
        toplevel .t2327
        menu .t2327.mb -tearoff 0
        .t2327 configure -menu .t2327.mb
        menu .t2327.mb.opt -tearoff 0
        .t2327.mb add cascade -label Opt -menu .t2327.mb.opt
        menu .t2327.mb.opt.sub -tearoff 0
        set m .t2327.mb.opt
        set ::t2327_a 0 ; set ::t2327_b 0 ; set ::t2327_seen {} ; set ::t2327_r one ; set ::t2327_back disk
        set ::t2327_c 0 ; set ::t2327_f 0 ; set ::t2327_d 0 ; unset -nocomplain ::t2327_arr
        $m add checkbutton -label a -variable ::t2327_a
        $m add checkbutton -label b -variable t2327_b -command {set ::t2327_seen $::t2327_b}
        $m add radiobutton -label r1 -variable ::t2327_r -value one -command {set ::t2327_seen r:$::t2327_r}
        $m add radiobutton -label r2 -variable ::t2327_r -value {two words} -command {set ::t2327_seen r:$::t2327_r}
        $m add checkbutton -label back -variable ::t2327_back -onvalue disk -offvalue memory -command {set ::t2327_back disk}
        $m add command -label c -command {incr ::t2327_c}
        $m add checkbutton -label f -variable ::t2327_f -command {error {the pick raised}}
        $m add checkbutton -label arr -variable {::t2327_arr(k 1)} -onvalue {on it} -offvalue off
        $m add cascade -label sub -menu $m.sub
        $m.sub add checkbutton -label d -variable ::t2327_d
        update

        check "S2327-S1 A TICKED ENTRY WITH NO COMMAND: the pick writes the setting's line, `set ::<variable> <its value now>`, and the next pick the other value (raised, what the log was handed, the pick's start noted; twice; the value at the end)" \
            [list [spied [list $m invoke 0]] [spied [list $m invoke 0]] $::t2327_a] \
            [list {0 {{set ::t2327_a 1}} 1} {0 {{set ::t2327_a 0}} 1} 0]

        check "S2327-S2 A TICKED ENTRY WHOSE COMMAND READS THE SETTING: the setting's line, then the entry's command as it is (a variable named without `::` is written as the global it is; what the command saw)" \
            [list [spied [list $m invoke 1]] $::t2327_seen] \
            [list [list 0 [list {set ::t2327_b 1} {set ::t2327_seen $::t2327_b}] 1] 1]

        check "S2327-S3 A RADIO ENTRY: the setting's line carries the entry's value, also a value of two words, then the entry's command (the second entry picked, then the first)" \
            [list [spied [list $m invoke 3]] [spied [list $m invoke 2]] $::t2327_r] \
            [list [list 0 [list {set ::t2327_r {two words}} {set ::t2327_seen r:$::t2327_r}] 1] [list 0 [list {set ::t2327_r one} {set ::t2327_seen r:$::t2327_r}] 1] one]

        check "S2327-S4 THE VALUE IS READ AFTER THE PICK: an entry whose command puts the value back (Tk set `memory`, the command set `disk` again) writes the value that stands, `disk`" \
            [list [spied [list $m invoke 4]] $::t2327_back] \
            [list [list 0 [list {set ::t2327_back disk} {set ::t2327_back disk}] 1] disk]

        check "S2327-S5 A COMMAND ENTRY OF THE MENU BAR, AS IT WAS: its command alone (raised, the lines, the start noted; how often it ran)" \
            [list [spied [list $m invoke 5]] $::t2327_c] \
            [list {0 {{incr ::t2327_c}} 1} 1]

        check "S2327-S6 A PICK THAT RAISES: the setting's line with the value Tk left, then `# failed:` and the command; the error is raised as before (raised, the lines, the value)" \
            [list [spied [list $m invoke 6]] $::t2327_f] \
            [list [list 1 [list {set ::t2327_f 1} {# failed: error {the pick raised}}] 1] 1]

        set r [spied [list $m invoke 7]]
        set line [lindex [lindex $r 1] 0]
        unset -nocomplain ::t2327_arr
        set rc [catch {uplevel #0 $line} e]
        check "S2327-S7 A NAME WITH A SPACE, AN ENTRY TWO CASCADES DOWN: the line is one command that sets that very variable when it is carried out (the line; carried out: raised, the value; the entry of the second cascade)" \
            [list $r $rc [expr {[info exists {::t2327_arr(k 1)}] ? [set {::t2327_arr(k 1)}] : {unset}}] [spied [list $m.sub invoke 0]]] \
            [list [list 0 [list {set {::t2327_arr(k 1)} {on it}}] 1] 0 {on it} {0 {{set ::t2327_d 1}} 1}]

        # the copy of the menu bar that Tk shows on the screen, which a hand picks in
        set copies {}
        foreach c [winfo children .t2327] { if {[winfo class $c] eq {Menu} && ![catch {$c cget -type} ty] && $ty eq {menubar}} { lappend copies $c } }
        set cm {}
        foreach c $copies { foreach s [winfo children $c] { if {[winfo class $s] eq {Menu} && ![catch {$s entrycget 0 -label} lb] && $lb eq {a}} { set cm $s } } }
        if {$cm eq {}} {
            puts "skip: S2327-S8 Tk made no copy of this window's menu bar on this display (copies: [llength $copies])"
        } else {
            set ::t2327_a 0
            check "S2327-S8 THE COPY OF THE MENU BAR THAT TK SHOWS, WHERE A HAND PICKS: a pick in it writes the setting's line as a pick in the menu itself does (the copy is another widget than the menu; raised, the lines, the start noted; the value)" \
                [list [expr {$cm ne $m}] [spied [list $cm invoke 0]] $::t2327_a] \
                [list 1 {0 {{set ::t2327_a 1}} 1} 1]
        }

        # menus that are not under a window's menu bar: as they were
        menu .t2327.pop -tearoff 0
        set ::t2327_p 0 ; set ::t2327_q 0 ; set ::t2327_om a
        .t2327.pop add checkbutton -label p -variable ::t2327_p
        .t2327.pop add checkbutton -label q -variable ::t2327_q -command {set ::t2327_seen q:$::t2327_q}
        tk_optionMenu .t2327.om ::t2327_om a b c
        pack .t2327.om ; update
        check "S2327-S9 A MENU THAT IS NOT UNDER A WINDOW'S MENU BAR, AS IT WAS: a pop-up menu's ticked entry with no command writes nothing, one with a command its command alone, an option menu's entry nothing (each: raised, the lines, the start noted; the three values)" \
            [list [spied {.t2327.pop invoke 0}] [spied {.t2327.pop invoke 1}] [spied {.t2327.om.menu invoke 2}] $::t2327_p $::t2327_q $::t2327_om] \
            [list {0 {} 0} {0 {{set ::t2327_seen q:$::t2327_q}} 1} {0 {} 0} 1 1 c]
        destroy .t2327
    }
}

group M {
    if {$GUI} {
        # the menus that are built, asked one by one
        set all {} ; set q [list .]
        while {[llength $q]} {
            set w [lindex $q 0] ; set q [lrange $q 1 end]
            foreach c [winfo children $w] { lappend q $c ; if {[winfo class $c] eq {Menu}} { lappend all $c } }
        }
        set n 0 ; set tks {} ; set ticked 0
        foreach mm $all {
            set last [$mm index end] ; if {$last eq {none}} continue
            for {set i 0} {$i <= $last} {incr i} {
                if {[$mm type $i] in {separator tearoff cascade}} continue
                incr n
                if {[$mm type $i] in {checkbutton radiobutton}} { incr ticked }
                if {[::menu_pick_is_tks $mm [$mm entrycget $i -command]]} { lappend tks [list $mm $i] }
            }
        }
        puts "note: S2327-M1 asked [llength $all] menus, $n entries, $ticked of them ticked or radio"
        check "S2327-M1 NOTHING OF THE TREE'S OWN IS TAKEN FOR TK'S: of the entries of every menu that is built in this xschem (the main window's menu bar, its cascades, the copies Tk shows), none is taken for a pick of Tk's own (menus were found; ticked or radio entries were found; the entries taken)" \
            [list [expr {[llength $all] > 0}] [expr {$ticked > 0}] $tks] [list 1 1 {}]
    }
}

# ---------------------------------------------------------------------------------------
# Highlight > `View only Probes`. Its command was the bare `xschem only_probes`, which switches
# the view whatever the tick says: the log's two lines of a pick (the setting's, then the
# command), given again in an xschem where the view was already on, left it OFF. The engine's
# command now takes the state (0 or 1) and the entry gives its tick; the bare command, which
# the key 5 and a script use, switches as before.
# The engine keeps the view in a value of its own that no `xschem get` answers. The bare
# command switches it and writes the tick's variable, so two bare calls read it and put it back.
proc probes_engine {} {
    xschem only_probes ; set other $::only_probes ; xschem only_probes
    return [expr {$other ? 0 : 1}]
}
proc probes_now {} { list $::only_probes [probes_engine] }
group P {
    if {[probes_engine]} { xschem only_probes }
    set got [list [probes_now]]
    foreach word {{} {} 1 1 0 0 1 {} {} maybe} {
        if {$word eq {}} { xschem only_probes } else { xschem only_probes $word }
        lappend got [probes_now]
    }
    check "S2327-P1 THE ENGINE'S COMMAND: with no word it switches the view, as before (off, on, off); with 1 it is on and stays on when given again, with 0 off and off again; the bare command after a 1 switches it off; a word that is neither 0 nor 1 switches, as every word did before (after each call: the tick's variable, the engine's own value)" \
        $got {{0 0} {1 1} {0 0} {1 1} {1 1} {0 0} {0 0} {1 1} {0 0} {1 1} {0 0}}
    if {[probes_engine]} { xschem only_probes }
}
group P {
    if {!$GUI} {
        puts "skip: S2327-P2 S2327-P3 there is no display: no menu is built and no key reaches the sheet (they run on the display arm and with --logdir)"
    } else {
        set m {} ; foreach w {.menubar.hilight .menubar.hilight.menu} { if {[winfo exists $w]} { set m $w } }
        set i -1 ; catch {set i [$m index {View only Probes}]}
        if {[probes_engine]} { xschem only_probes }
        set a [spied [list $m invoke $i]] ; set a1 [probes_now]
        set b [spied [list $m invoke $i]] ; set b1 [probes_now]
        # the tick and the engine apart: a script sets the variable, the engine still has the view off
        set ::only_probes 1
        set c [spied [list $m invoke $i]] ; set c1 [probes_now]
        check "S2327-P2 THE ENTRY GIVES ITS TICK: a pick from off writes the setting's line and the entry's command, which names the tick, and the view is on; the next pick the same with 0, and it is off; and where a script had set the variable to 1 with the view still off, the pick takes the tick off and the view STAYS off, as the tick says (the entry was found; each pick: raised, the lines, the start noted; then the variable and the engine's value)" \
            [list [expr {$i >= 0}] $a $a1 $b $b1 $c $c1] \
            [list 1 [list 0 [list {set ::only_probes 1} {xschem only_probes $::only_probes}] 1] {1 1} \
                    [list 0 [list {set ::only_probes 0} {xschem only_probes $::only_probes}] 1] {0 0} \
                    [list 0 [list {set ::only_probes 0} {xschem only_probes $::only_probes}] 1] {0 0}]
        if {[probes_engine]} { xschem only_probes }
        # the key 5 has its own code in the engine: it switches, and since the keys write the
        # value (the issue's part about keys; tests/headless/test_key_setting_value_in_log_2327.tcl)
        # each press hands the log the two lines of the entry's pick.
        set n0 [::menu_pick_log_size]
        set k [spied {xschem callback .drw 2 400 300 53 0 0 0}] ; set k1 [probes_now]
        set l [spied {xschem callback .drw 2 400 300 53 0 0 0}] ; set l1 [probes_now]
        check "S2327-P3 THE KEY 5 WRITES WHAT THE ENTRY'S PICK WRITES: the key switches the view on and the next press off, and each press hands the log the setting's line with the value it left and the entry's command; a key is no pick (each press: raised, the lines, a pick's start noted; the variable and the engine's value; what the log's file gained under the stand-in)" \
            [list $k $k1 $l $l1 [expr {[::menu_pick_log_size] - $n0}]] \
            [list [list 0 [list {set ::only_probes 1} {xschem only_probes $::only_probes}] 0] {1 1} [list 0 [list {set ::only_probes 0} {xschem only_probes $::only_probes}] 0] {0 0} 0]
        if {[probes_engine]} { xschem only_probes }
    }
}

# ---------------------------------------------------------------------------------------
# the session and its replays, each in a second xschem
set RC [file join $scratch rc2327]
proc write_rc {simdir} {
    file mkdir $simdir
    wfile $::RC "set XSCHEM_LIBRARY_DEFS {$::XSCHEM_LIBRARY_DEFS}\nset library_registry_defs_only 1\nset XSCHEM_LIBRARY_PATH {}\nset no_recent_files 1\nset startup_quiz 0\nset autosave_backup 0\nset netlist_dir {$simdir}"
}
set COMMON2327 {
set ::autosave_backup 0
set ::boxes 0 ; set ::boxans no
foreach b {tk_messageBox alert_ ask_save already_open_question input_line} { catch {rename ::$b ::${b}_c2327} }
proc ::tk_messageBox {args} { incr ::boxes ; return $::boxans }
proc ::alert_ {args} { incr ::boxes ; return 1 }
proc ::ask_save {args} { incr ::boxes ; return {} }
proc ::already_open_question {args} { incr ::boxes ; return ok }
proc ::input_line {args} { incr ::boxes ; return {} }
proc val {v} { if {[catch {set ::$v} r]} { return (unset) } ; return $r }
# the engine's own value of the view that shows only the probes: no `xschem get` answers it;
# the bare command switches it and writes the tick's variable, so two bare calls read it
proc probes_engine {} {
    if {[catch {xschem only_probes ; set other $::only_probes ; xschem only_probes} e]} { return {(no answer)} }
    return [expr {$other ? 0 : 1}]
}
proc settings {} {
    set o {}
    foreach v {transparent_svg flat_netlist draw_grid autotrim_wires enable_stretch constr_mv only_probes} { lappend o $v [val $v] }
    lappend o engine:constr_mv [expr {[catch {xschem get constr_mv} r] ? {(no answer)} : $r}]
    lappend o engine:only_probes [probes_engine]
    return $o
}
# (not named `entry`: a form of the product makes its fields with Tk's command of that name)
proc menu_entry {path} {
    set m .menubar
    foreach lab [lrange $path 0 end-1] {
        set sub {} ; set n [$m index end]
        for {set i 0} {$i <= $n} {incr i} {
            if {[$m type $i] eq {cascade} && [string match $lab [$m entrycget $i -label]]} { set sub [$m entrycget $i -menu] ; break }
        }
        if {$sub eq {}} { error "no cascade `$lab` in $m" }
        set m $sub
    }
    set n [$m index end]
    for {set i 0} {$i <= $n} {incr i} {
        if {[$m type $i] in {checkbutton radiobutton command} && [$m entrycget $i -label] eq [lindex $path end]} { return [list $m $i] }
    }
    error "no entry `[lindex $path end]` in $m"
}
proc netlist_press {to} {
    set f [file join $::netlist_dir tb.spice]
    file delete -force $f
    set rc [catch {.menubar invoke [.menubar index Netlist]} e] ; update
    if {![file exists $f]} { return [list nofile $rc [string range $e 0 80]] }
    file copy -force $f $to
    return written
}
proc report {what} {
    set f [open {@OUT@} w] ; puts $f $what ; close $f
    catch {xschem set_modify 0}
    exit
}
after 120000 {report {waiting: the second xschem did not come to its end}}
}
set SESSION2327 {
proc pick {name path} {
    xschem log_action "# pick: $name"
    lassign [menu_entry $path] m i
    set v [$m entrycget $i -variable] ; set b [val $v] ; set n0 $::boxes
    set rc [catch {$m invoke $i} e] ; update
    lappend ::picks $name [list var $v before $b after [val $v] raised $rc boxes [expr {$::boxes - $n0}] cmd [$m entrycget $i -command]]
}
# the menus of Tk's own file chooser, each entry picked while the chooser waits; then Cancel
proc chooser_picks {{n 0}} {
    set d .__tk_filedialog
    # not up yet, or not yet waiting: looked for again, with a bound (the end of the wait below is the last one)
    if {![winfo exists $d] || ![winfo ismapped $d]} {
        if {$n < 60} { after 250 [list chooser_picks [expr {$n + 1}]] } else { set ::tkmenus nodialog }
        return
    }
    set ms {} ; set bs {} ; set q [list $d]
    while {[llength $q]} {
        set w [lindex $q 0] ; set q [lrange $q 1 end]
        foreach c [winfo children $w] {
            lappend q $c
            if {[winfo class $c] eq {Menu}} { lappend ms $c }
            if {[winfo class $c] in {Button TButton}} { lappend bs $c }
        }
    }
    set ::tkmenus [llength $ms]
    foreach m $ms {
        set n [$m index end] ; if {$n eq {none}} continue
        for {set i 0} {$i <= $n} {incr i} {
            if {[$m type $i] in {separator tearoff cascade}} continue
            lappend ::tkcmds [string range [string trimleft [$m entrycget $i -command]] 0 22]
            catch {$m invoke $i} ; catch {update}
        }
    }
    foreach b $bs { if {[winfo exists $b] && [string match -nocase *cancel* [$b cget -text]]} { catch {$b invoke} ; return } }
    set ::tk::Priv(selectFilePath) {}
}
# PICKS MADE WHILE ANOTHER ENTRY'S FORM WAITS. The first entry is picked from here and waits
# in its form (no grab); what a hand does meanwhile is done from a timer, step by step: each
# step waits, with a bound, until the forms it names are on the screen, and a step that picks
# an entry which waits itself leaves the next step to a timer first. A form is left by its
# `Cancel`. `tick` is Options > `Transparent SVG background`, a ticked entry with no command.
# `tool` is the toolbar's `Insert Text` button (it gives `xschem place_text` bare: no door
# writes a line for it; its form `Enter text` waits as an entry's does); its note says
# whether the button is there and how many things were selected when it was pressed.
proc form_up {w} { expr {[winfo exists $w] && [winfo ismapped $w]} }
proc form_leave {w} {
    set q [list $w]
    while {[llength $q]} {
        set c [lindex $q 0] ; set q [lrange $q 1 end]
        foreach k [winfo children $c] { lappend q $k }
        if {[winfo class $c] in {Button TButton} && ![catch {$c cget -text} t] && [lindex $t 0] eq {Cancel}} { catch {$c invoke} ; return cancel }
    }
    catch {destroy $w} ; return destroyed
}
proc steps_run {tok steps n} {
    if {$tok != $::steptok || ![llength $steps]} return
    lassign [lindex $steps 0] need what arg
    foreach w $need {
        if {![form_up $w]} {
            if {$n < 80} { after 100 [list steps_run $tok $steps [expr {$n + 1}]] } else { lappend ::stepnote [list never-up $w] ; foreach f {.dialog .load} { if {[winfo exists $f]} { form_leave $f } } }
            return
        }
    }
    after 150 [list steps_run $tok [lrange $steps 1 end] 0]
    switch -- $what {
        tick  { lassign [menu_entry {Options {Transparent SVG background}}] m i ; set b $::transparent_svg ; catch {$m invoke $i} ; lappend ::stepnote [list tick [expr {$b ne $::transparent_svg}] grab [grab current]] }
        pick  { lassign [menu_entry $arg] m i ; lappend ::stepnote [list pick [lindex $arg end]] ; catch {$m invoke $i} }
        leave { lappend ::stepnote [list leave $arg [form_leave $arg]] }
        tool  { set b .toolbar.bToolInsertText ; lappend ::stepnote [list tool [winfo exists $b] [llength [xschem selection]]] ; if {[winfo exists $b]} { catch {$b invoke} } }
    }
}
proc inside {name path steps {before {}}} {
    xschem log_action "# pick: $name"
    if {$before ne {}} { uplevel #0 $before ; update idletasks }
    set ::stepnote {} ; set tok [incr ::steptok]
    after 200 [list steps_run $tok $steps 0]
    lassign [menu_entry $path] m i
    set rc [catch {$m invoke $i} e] ; update
    incr ::steptok
    set left {} ; foreach f {.dialog .load} { if {[winfo exists $f]} { lappend left $f ; form_leave $f } }
    lappend ::picks $name [list raised $rc steps $::stepnote still-up $left svg $::transparent_svg sel [llength [xschem selection]] err [string range $e 0 300]]
}
proc go {} {
    set ::picks {} ; set ::tkmenus {} ; set ::tkcmds {} ; set ::steptok 0
    pick A {Options {Transparent SVG background}}
    pick B {Options {Netlist format / Symbol mode} {Flat netlist}}
    pick C {Options {Draw grid}}
    pick E {Options {Auto Join/Trim Wires}}
    pick D {Options {Enable stretch}}
    pick R {Edit {Constrained Horizontal move}}
    pick V {Highlight {View only Probes}}
    xschem log_action "# pick: N"
    set net [netlist_press {@SESSION_SPICE@}]
    xschem log_action "# pick: T"
    after 600 chooser_picks
    after 20000 {set ::tk::Priv(selectFilePath) {}}
    catch {tk_getOpenFile -title {a chooser of this suite} -initialdir {@SCRATCH@} -filetypes {{{Action logs} {.log}} {{All files} *}}}
    xschem log_action "# pick: K"
    set end [settings]
    set ::boxans no
    pick U {Options {Undo buffer on Disk}}
    inside F1 {Tools Search} {{.dialog tick} {.dialog leave .dialog}}
    inside F2 {File Merge} {{.load tick} {.load leave .load}}
    inside F3 {Properties {Edit Header/License text}} {{.dialog tick} {.dialog leave .dialog}}
    inside F4 {Tools Search} {{.dialog pick {File Merge}} {{.dialog .load} leave .load} {.dialog leave .dialog}}
    inside F5 {Tools Search} {{.dialog pick {File Merge}} {{.dialog .load} leave .dialog} {.load leave .load}}
    inside F6 {Tools Search} {{.dialog pick {File Merge}} {{.dialog .load} tick} {{.dialog .load} leave .load} {.dialog leave .dialog}}
    inside F7 {File Merge} {{.load tick} {.load tool} {{.load .dialog} leave .dialog} {.load leave .load}} {xschem unselect_all ; xschem select instance 0}
    xschem log_action "# pick: Z"
    report [list ended log [xschem get actionlog_filename] picks $::picks netlist $net tkmenus $::tkmenus tkcmds $::tkcmds end $end]
}
after 700 {if {[catch {go} e]} { report [list raised $e $::errorInfo] }}
}
set REPLAY2327 {
set ::said {}
catch {rename ::ciw_echo ::ciw_echo_c2327}
proc ::ciw_echo {line {tag {}}} { lappend ::said $line ; return }
proc go {} {
    # the entries picked in the menu before the log is given again (a script's own picks: no line)
    set pre {}
    if {[info exists ::pre2327]} { foreach path $::pre2327 { lassign [menu_entry $path] m i ; catch {$m invoke $i} ; catch {update} } ; set pre [settings] }
    set ans {} ; set rc [catch {set ans [replay_action_log_run {@LOG@}]} e]
    catch {update}
    set end [settings]
    set net [netlist_press {@REPLAY_SPICE@}]
    report [list ended answer $ans raised $rc stopped [lsearch -all -inline -glob $::said {*STOPPED*}] boxes $::boxes netlist $net end $end pre $pre]
}
after 700 {if {[catch {go} e]} { report [list raised $e $::errorInfo] }}
}
proc child {script map logdir} {
    set out [file join $::scratch child.out] ; set pr [file join $::scratch child.tcl]
    file delete -force $out
    wfile $pr [string map [concat [list @OUT@ $out @SCRATCH@ $::scratch] $map] "$::COMMON2327\n$script"]
    set how --nolog ; if {$logdir ne {}} { file delete -force $logdir ; file mkdir $logdir ; set how [list --logdir $logdir] }
    set rc [catch {exec timeout 150 [info nameofexecutable] {*}$how --rcfile $::RC --script $pr $::TB >& [file join $::scratch child.log]} e]
    set r nofile
    if {[file exists $out]} { set r [string trim [rbin $out]] }
    if {[lindex $r 0] ne {ended}} {
        puts "note: a second xschem ended otherwise: exit {[string range $e 0 200]} report {[string range $r 0 600]}"
        return [list $r]
    }
    # `ended`, and then the report as a dictionary
    return [list ended [lrange $r 1 end]]
}
# the lines the log holds between the mark of one pick and the next mark
proc seg {lines name} {
    set o {} ; set in 0
    foreach l $lines {
        if {[string match {# pick: *} $l]} { set in [expr {$l eq "# pick: $name"}] ; continue }
        if {$in} { lappend o [string trim $l] }
    }
    return [live $o]
}
# the same, with the comment of a door that did nothing kept among the live lines (issue 2373:
# an entry whose form was left writes that comment where it wrote its own command)
proc segd {lines name} {
    set o {} ; set in 0
    foreach l $lines {
        if {[string match {# pick: *} $l]} { set in [expr {$l eq "# pick: $name"}] ; continue }
        if {$in && ([string index [string trim $l] 0] ne {#} || [string match {# declined: *} [string trim $l]])} { lappend o [string trim $l] }
    }
    return $o
}

group L {
    if {!$GUI} {
        puts "skip: S2327-L1 S2327-L2 S2327-L3 S2327-L4 S2327-L5 S2327-L6 S2327-L7 S2327-L8 S2327-L9 S2327-L10 S2327-L11 S2327-L11b S2327-L12 S2327-L13 S2327-L14 S2327-I1 S2327-I2 S2327-I3 S2327-I4 S2327-I5 S2327-I6 S2327-I7 there is no display: no menu is built (they run on the display arm and with --logdir)"
    } else {
        set SS [file join $scratch session.spice] ; set RS [file join $scratch replay.spice]
        file delete -force $SS $RS
        write_rc [file join $scratch sim_s]
        set s [child $SESSION2327 [list @SESSION_SPICE@ $SS] [file join $scratch logdir_s]]
        set ok [expr {[lindex $s 0] eq {ended}}] ; set s [lindex $s 1]
        set log {} ; set P {} ; set send {}
        if {$ok} {
            set log [lines_of [rbin [dict get $s log]]]
            set P [dict get $s picks] ; set send [dict get $s end]
        }
        proc pk {name key} { if {[dict exists $::P $name]} { return [dict get [dict get $::P $name] $key] } ; return (no-pick) }

        check "S2327-L1 NO COMMAND (Options > `Transparent SVG background`): the pick changes the setting and the log gains the setting's line (the session ended; the value changed; the lines)" \
            [list $ok [expr {[pk A before] ne [pk A after]}] [seg $log A]] [list 1 1 [list "set ::transparent_svg [pk A after]"]]
        check "S2327-L2 A COMMAND THAT READS THE SETTING (Options > Netlist format / Symbol mode > `Flat netlist`): the setting's line, then the entry's command as it was (the value after the pick; the lines)" \
            [list [pk B after] [seg $log B]] [list 1 [list {set ::flat_netlist 1} [string trim [pk B cmd]]]]
        check "S2327-L3 A COMMAND THAT NAMES NEITHER (Options > `Draw grid`, `xschem redraw`): the setting's line, then the command (the value changed; the lines)" \
            [list [expr {[pk C before] ne [pk C after]}] [seg $log C]] [list 1 [list "set ::draw_grid [pk C after]" [string trim [pk C cmd]]]]
        check "S2327-L4 THE ENGINE WROTE A LINE THAT DOES NOT HOLD THE VALUE (Options > `Auto Join/Trim Wires` ticked: `xschem trim_wires`): the setting's line follows the engine's (the value after; the lines)" \
            [list [pk E after] [seg $log E]] [list 1 [list {xschem trim_wires} {set ::autotrim_wires 1}]]
        check "S2327-L5 THE ENGINE WROTE THE SETTING WITH ITS VALUE (Options > `Enable stretch`): that one line and no second (the value changed; the lines)" \
            [list [expr {[pk D before] ne [pk D after]}] [seg $log D]] [list 1 [list "xschem set enable_stretch [pk D after]"]]
        check "S2327-L6 A RADIO ENTRY (Edit > `Constrained Horizontal move`): the setting's line, then the entry's command (the value after; the lines)" \
            [list [pk R after] [seg $log R]] [list 1 [list {set ::constr_mv 1} {xschem set constr_mv 1}]]
        check "S2327-L7 THE BOX ANSWERED NO (Options > `Undo buffer on Disk`): the pick asked its box once, the answer put the value back, and the setting's line holds the value that stands, not the one Tk had set (boxes asked; the value before and after the same; the lines)" \
            [list [pk U boxes] [expr {[pk U before] eq [pk U after]}] [seg $log U]] [list 1 1 [list "set ::undo_type [pk U after]" switch_undo]]
        set tkc {} ; set tkm {}
        if {$ok} { set tkc [dict get $s tkcmds] ; set tkm [dict get $s tkmenus] }
        set own 0 ; foreach c $tkc { if {[regexp {^(::tk::|set ::tk::)} $c]} { incr own } }
        puts "note: S2327-L8 Tk's chooser held $tkm menus; [llength $tkc] entries were picked"
        check "S2327-L8 THE MENUS OF TK'S OWN FILE CHOOSER (asked as built: every entry of every menu under `.__tk_filedialog`, picked while the chooser waits): entries were found, each one's command is Tk's own, and the log gained no line (entries found; all of them Tk's; the lines)" \
            [list [expr {[llength $tkc] > 0}] [expr {$own == [llength $tkc]}] [seg $log T]] [list 1 1 {}]

        # the session's log, up to the mark before the pick of the undo's entry, given again
        set upto {} ; foreach l $log { if {$l eq {# pick: K}} break ; lappend upto $l }
        set LOGF [file join $scratch session_given_again.log]
        wfile $LOGF [join $upto \n]
        put $TB $TB0
        write_rc [file join $scratch sim_r]
        set r [child $REPLAY2327 [list @LOG@ $LOGF @REPLAY_SPICE@ $RS] {}]
        set rok [expr {[lindex $r 0] eq {ended}}] ; set r [lindex $r 1]
        set rend {} ; set rstop ? ; set rnet ?
        if {$rok} { set rend [dict get $r end] ; set rstop [dict get $r stopped] ; set rnet [dict get $r netlist] }
        check "S2327-L9 THE SESSION'S LOG GIVEN AGAIN IN A FRESH XSCHEM ENDS WITH THE SESSION'S SETTINGS: no line stops the replay, and the six settings picked (the menu's marks, and the engine's own value of the constrained move) stand as the session left them (the replay ended; its stops; its settings against the session's; the engine's constrained move in the session)" \
            [list $rok $rstop [expr {$rend eq $send && $send ne {}}] [expr {$ok ? [dict get $send engine:constr_mv] : {?}}]] [list 1 {} 1 1]
        if {!($rend eq $send)} { puts "note: S2327-L9 the session ended {$send}\nnote: S2327-L9 the replay ended  {$rend}" }
        set same ? ; set sz 0 ; set subs ?
        if {[file exists $SS] && [file exists $RS]} {
            set same [expr {[rbin $SS] eq [rbin $RS]}] ; set sz [expr {[file size $SS] > 0}]
            set subs [regexp -all -line {^\.subckt} [rbin $SS]]
        }
        check "S2327-L10 THE NETLIST BUTTON AFTER THE REPLAY WRITES THE SESSION'S NETLIST: the file the session's `Netlist` press wrote (flat, as ticked) and the file the same press writes after the replay hold the same bytes (the session wrote one; the replay's press wrote one; it is not empty; the session's holds no line that begins `.subckt`, though the bench holds a block; the same bytes)" \
            [list [expr {$ok ? [dict get $s netlist] : {?}}] $rnet $sz $subs $same] [list written written 1 0 1]

        # a log of before the change: the same lines without the settings' lines and without
        # Tk's; and one that holds the line of Tk's chooser
        # (the entry `View only Probes` wrote the bare `xschem only_probes` then, which switches)
        set old {} ; set bare 0
        foreach l $upto {
            if {[string match {set ::*} $l] || [string match {*::tk::*} $l]} continue
            if {[string trim $l] eq {xschem only_probes $::only_probes}} { set l {xschem only_probes} ; incr bare }
            lappend old $l
        }
        wfile $LOGF [join $old \n]
        put $TB $TB0
        set r [child $REPLAY2327 [list @LOG@ $LOGF @REPLAY_SPICE@ $RS] {}]
        set rok [expr {[lindex $r 0] eq {ended}}] ; set r [lindex $r 1]
        set v ? ; set rstop ? ; set pv ?
        if {$rok} { set rstop [dict get $r stopped] ; set v [dict get [dict get $r end] flat_netlist] ; set pv [list [dict get [dict get $r end] only_probes] [dict get [dict get $r end] engine:only_probes]] }
        check "S2327-L11 A LOG OF BEFORE THE CHANGE REPLAYS AS IT DID: the session's lines without the settings' lines (and with the bare `xschem only_probes` that the probes entry wrote then), given again, stop nowhere, leave `Flat netlist` unticked, as a fresh xschem has it, and switch the view of the probes on from off (the replay ended; its stops; the tick; the bare lines in that log; the view's variable and the engine's value)" \
            [list $rok $rstop $v $bare $pv] [list 1 {} 0 1 {1 1}]
        put $TB $TB0
        set r [child "set ::pre2327 {{Highlight {View only Probes}}}\n$REPLAY2327" [list @LOG@ $LOGF @REPLAY_SPICE@ $RS] {}]
        set rok [expr {[lindex $r 0] eq {ended}}] ; set r [lindex $r 1]
        set pv ? ; set pp ?
        if {$rok} { set pp [dict get [dict get $r pre] only_probes] ; set pv [list [dict get [dict get $r end] only_probes] [dict get [dict get $r end] engine:only_probes]] }
        check "S2327-L11b THAT OLDER LOG WHERE THE VIEW WAS ALREADY ON, AS IT DID: its bare command switches, so the view of the probes ends off there (issue 2327's Limits: a log written before the entry gave its tick holds the switch) (the replay ended; the tick before it; the variable and the engine's value after it)" \
            [list $rok $pp $pv] [list 1 1 {0 0}]
        wfile $LOGF "::tk::dialog::file::SetFilter .__tk_filedialog {{All files (*)} *}\nset ::flat_netlist 1"
        put $TB $TB0
        set r [child $REPLAY2327 [list @LOG@ $LOGF @REPLAY_SPICE@ $RS] {}]
        set rok [expr {[lindex $r 0] eq {ended}}] ; set r [lindex $r 1]
        set v ? ; set n ?
        if {$rok} { set n [llength [dict get $r stopped]] ; set v [dict get [dict get $r end] flat_netlist] }
        check "S2327-L12 AN OLDER LOG THAT HOLDS THE LINE OF TK'S CHOOSER STILL STOPS THERE (issue 2327's Limits: the lines are no longer written; a replay does not step over one): given again where no chooser was up, the replay stops at that line and the line after it is not carried out (the replay ended; stops; the tick)" \
            [list $rok $n $v] [list 1 1 0]
        put $TB $TB0

        check "S2327-L13 THE ENTRY THAT GIVES ITS TICK (Highlight > `View only Probes`): the setting's line, then the entry's command, which names the tick (the value after the pick; the lines)" \
            [list [pk V after] [seg $log V]] [list 1 [list {set ::only_probes 1} {xschem only_probes $::only_probes}]]

        # the session's log given again where three of its settings already stand at the OTHER
        # value than a fresh xschem has: picked in the menu before the replay (a ticked entry
        # once, a radio group's other entry)
        wfile $LOGF [join $upto \n]
        put $TB $TB0
        write_rc [file join $scratch sim_r]
        set r [child "set ::pre2327 {{Highlight {View only Probes}} {Options {Netlist format / Symbol mode} {Flat netlist}} {Edit {Constrained Vertical move}}}\n$REPLAY2327" [list @LOG@ $LOGF @REPLAY_SPICE@ $RS] {}]
        set rok [expr {[lindex $r 0] eq {ended}}] ; set r [lindex $r 1]
        set rend {} ; set rstop ? ; set pre {}
        if {$rok} { set rend [dict get $r end] ; set rstop [dict get $r stopped] ; foreach k {only_probes engine:only_probes flat_netlist} { lappend pre [dict get [dict get $r pre] $k] } ; lappend pre [expr {[dict get [dict get $r pre] constr_mv] ni {0 1}}] }
        check "S2327-L14 THE SESSION'S LOG GIVEN AGAIN WHERE THE SETTINGS STOOD AT THE OTHER VALUE: `View only Probes` and `Flat netlist` ticked and the other entry of the constrained move's group picked in the menu before the replay (a ticked entry whose command gives its tick, one whose command reads the setting, a radio entry); the replay stops nowhere and ends with the session's settings, the view of the probes ON in the tick and in the engine (the replay ended; before it: the probes' tick, the engine's value, the flat netlist's tick, the constrained move at another entry; its stops; its settings against the session's; the view at the session's end)" \
            [list $rok $pre $rstop [expr {$rend eq $send && $send ne {}}] [expr {$ok ? [list [dict get $send only_probes] [dict get $send engine:only_probes]] : {?}}]] [list 1 {1 1 1 1} {} 1 {1 1}]
        if {!($rend eq $send)} { puts "note: S2327-L14 the session ended {$send}\nnote: S2327-L14 the replay ended  {$rend}" }
        put $TB $TB0

        # a pick made while another entry's form waits
        proc steps_of {name} { if {[dict exists $::P $name]} { return [dict get [dict get $::P $name] steps] } ; return (no-pick) }
        # (issue 2373: an entry whose form was left writes the comment of a door that did
        # nothing where it wrote its own command)
        foreach {name what line} {
            F1 {Tools > `Search`} {# declined: property_search}
            F2 {File > `Merge`} {# declined: xschem merge}
            F3 {Properties > `Edit Header/License text`} {# declined: update_schematic_header}
        } row {I1 I2 I3} {
            set lines [segd $log $name]
            check "S2327-$row A TICK MADE WHILE ANOTHER ENTRY'S FORM WAITS ($what picked, its form up with no grab; Options > `Transparent SVG background` picked meanwhile; the form left by `Cancel`): the log holds the tick's line and then the line of the entry that waited, once (the tick changed the setting with no grab held, then the form was left; nothing was still up; the lines)" \
                [list [lrange [steps_of $name] 0 0] [lindex [steps_of $name] 1 0] [pk $name still-up] [lrange $lines 1 end] [string match {set ::transparent_svg ?} [lindex $lines 0]]] \
                [list {{tick 1 grab {}}} leave {} [list $line] 1]
        }
        check "S2327-I4 A SECOND ENTRY'S FORM INSIDE THE FIRST'S, THE SECOND LEFT FIRST (Tools > `Search` up, File > `Merge` picked meanwhile, Merge's form left, then Search's): each entry's line once, the second's first (nothing was still up; the lines)" \
            [list [pk F4 still-up] [segd $log F4]] [list {} {{# declined: xschem merge} {# declined: property_search}}]
        check "S2327-I5 THE SAME TWO, THE FIRST ENTRY'S FORM LEFT FIRST (Search's form left while Merge's still waits, then Merge's): the same two lines, each once (nothing was still up; the lines)" \
            [list [pk F5 still-up] [segd $log F5]] [list {} {{# declined: xschem merge} {# declined: property_search}}]
        set lines [segd $log F6]
        check "S2327-I6 A PICK INSIDE A PICK INSIDE A PICK (Search up, Merge picked, the tick made while both wait, Merge's form left, then Search's): the tick's line, Merge's line, Search's line, each once (nothing was still up; the first line is the tick's; the others)" \
            [list [pk F6 still-up] [string match {set ::transparent_svg ?} [lindex $lines 0]] [lrange $lines 1 end]] [list {} 1 {{# declined: xschem merge} {# declined: property_search}}]
        # a start made by a toolbar button after a pick inside the pick that waits
        set lines [segd $log F7] ; set tool {} ; foreach st [steps_of F7] { if {[lindex $st 0] eq {tool}} { set tool $st } }
        if {[lindex $tool 1] ne {1}} {
            puts "skip: S2327-I7 a start made by the toolbar's `Insert Text` button after a tick, while an entry's form waits -- no such button in this session's window (steps: [steps_of F7])"
        } else {
            check "S2327-I7 A START MADE BY A TOOLBAR BUTTON AFTER A TICK, WHILE AN ENTRY'S FORM WAITS (a device selected; File > `Merge` picked, its chooser up with no grab; Options > `Transparent SVG background` picked meanwhile; then the toolbar's `Insert Text` button, which lets the device go and opens the form `Enter text`; both forms left by `Cancel`): the file holds the tick's line, then the line of the start, then the line of the entry that waited, each once. The pick inside ends without saying that a door's command begins, so the start is not taken for a start of the entry that waits, whose own line lets nothing go (one thing was selected at the button; nothing is selected at the end; nothing was still up; the last three lines)" \
                [list [lindex $tool 2] [pk F7 sel] [pk F7 still-up] [string match {set ::transparent_svg ?} [lindex $lines end-2]] [lrange $lines end-1 end]] \
                [list 1 0 {} 1 {{xschem unselect_all 1 start} {# declined: xschem merge}}]
        }
    }
}

# ---------------------------------------------------------------------------------------
# The other two windows that carry a menu bar. A session of this suite's own (a bench in the
# layout a session needs), its ASE-L window and its Waveforms window brought up by their own
# procs. One ticked entry of each bar is picked (`<menu> invoke <index>`), the lines are read
# from the log's file, the entry is picked back to the other value, and the kept lines are
# given again by the door's runner: the setting must stand as the first pick left it.
proc log_from {n0} {
    set fd [open [xschem get actionlog_filename] r] ; seek $fd $n0 ; set t [read $fd] ; close $fd
    return [live [lines_of $t]]
}
proc given_again {lines} {
    set f [file join $::scratch given_again_w.log]
    wfile $f [join $lines \n]
    set rc [catch {replay_action_log_run $f} ans] ; catch {update}
    return [list $rc $ans]
}
proc ticked {m i} { expr {[set ::[string trimleft [$m entrycget $i -variable] :]] eq [$m entrycget $i -onvalue]} }
group W {
    set lf {} ; catch {set lf [xschem get actionlog_filename]}
    if {!$GUI} {
        puts "skip: S2327-W1 S2327-W2 S2327-W3 there is no display: neither window is built (they run with --logdir)"
    } elseif {$lf eq {} || ![file exists $lf]} {
        puts "skip: S2327-W1 S2327-W2 S2327-W3 read the session log's file, which this start does not write: tests/headless/run_suites.sh --logdir test_menu_tick_value_in_log_2327 (the display lane of the full regression has it)"
    } else {
        set mlib [file join $scratch mlib]
        file mkdir [file join $mlib bench schematic]
        wfile [file join $mlib bench schematic bench.sch] "$head
C {devices/vsource} 0 0 0 0 {name=V1 value=1}
C {devices/lab_pin} 0 -30 0 0 {name=l1 lab=IN}
C {devices/lab_pin} 0 30 0 0 {name=l2 lab=0}
C {devices/res} 350 0 0 0 {name=RD value=9k}
C {devices/lab_pin} 350 -30 0 0 {name=l9 lab=IN}
C {devices/lab_pin} 350 30 0 0 {name=l10 lab=0}"
        library_new_view mlib bench ngspice_state1 ngspice_state1
        set key [ase::session_key mlib bench ngspice_state1]
        ase::session_open $key [file normalize [xschem cellview_path mlib/bench ngspice_state1]]
        set st [ase::session_state $key]
        dict set st rundir [file join $scratch mrun]
        ase::session_update $key $st
        ase::open_state mlib bench ngspice_state1
        update
        set top [ase::ui::window_for $key]

        # ASE-L, Results > `Auto Plot Outputs After Simulation`: its own proc writes a line that
        # holds the value, in its own words; the setting's line follows it
        set m $top.mb.results ; set i -1 ; catch {set i [$m index [ase::ui::lbl_plot_after_sim_menu]]}
        set under [expr {$i >= 0 && [::menu_pick_setting $m ::menu_real_$m $i] ne {}}]
        set b [ticked $m $i] ; set n0 [::menu_pick_log_size]
        $m invoke $i ; update
        set lines [log_from $n0] ; set a [ticked $m $i]
        $m invoke $i ; update
        set back [ticked $m $i]
        set r [given_again $lines]
        check "S2327-W1 AN ENTRY OF THE ASE-L WINDOW'S MENU BAR (Results > `Auto Plot Outputs After Simulation`): the entry is taken for one under a menu bar; the pick changes the tick; the log gains the line of the entry's own proc and then the setting's line with the value the pick left; picked back and those lines given again, the tick and the session's own value stand as the first pick left them (under a bar; the tick changed; the lines; picked back; the replay's answer; the tick and the session's value against the first pick's)" \
            [list $under [expr {$a != $b}] $lines [expr {$back == $b}] $r [expr {[ticked $m $i] == $a}] [expr {[ase::plot_after_sim_of [ase::session_state $key]] == $a}]] \
            [list 1 1 [list [list ase::ui::set_plot_after_sim $key $a] [list set ::ase::ui::plotafter($key) $a]] 1 {0 1} 1 1]

        # Waveforms, Graph > `Shared X Axis`: its command reads the tick, which no line held
        set vopen [wviewer::open $key] ; update
        set vtop [wviewer::window_for $key]
        set m $vtop.wvmenubar.graph ; set i -1 ; catch {set i [$m index {Shared X Axis}]}
        set under [expr {$i >= 0 && [::menu_pick_setting $m ::menu_real_$m $i] ne {}}]
        set b [ticked $m $i] ; set n0 [::menu_pick_log_size]
        $m invoke $i ; update
        set lines [log_from $n0] ; set a [ticked $m $i]
        $m invoke $i ; update
        set back [ticked $m $i]
        set r [given_again $lines]
        check "S2327-W2 AN ENTRY OF THE WAVEFORMS WINDOW'S MENU BAR (Graph > `Shared X Axis`, whose command reads the tick): the window came up; the entry is taken for one under a menu bar; the pick changes the tick; the log gains the setting's line and then the entry's command; picked back and those lines given again, the tick stands as the first pick left it (the window; under a bar; the tick changed; the lines; picked back; the replay's answer; the tick against the first pick's)" \
            [list $vopen $under [expr {$a != $b}] $lines [expr {$back == $b}] $r [expr {[ticked $m $i] == $a}]] \
            [list 1 1 1 [list [list set ::wviewer::sharedx($key) $a] [list wviewer::sharedx_toggle $key]] 1 {0 1} 1]

        # Waveforms, the menu of an axis (a pop-up, not under the bar): a radio entry whose own
        # proc writes the value in its line; no setting's line is added; given again it sets the scale
        proc xlog {key} { wviewer::dget [lindex [dict get [wviewer::layout_for $key] graphs] 0] logx 0 }
        set m [wviewer::axis_menu_build $key 0 x]
        set i -1 ; catch {set i [$m index {Log X}]}
        set b [xlog $key] ; set n0 [::menu_pick_log_size]
        catch {$m invoke $i} ; update
        set lines [log_from $n0] ; set a [xlog $key]
        wviewer::set_axis_scale $key 0 x 0 ; update
        set back [xlog $key]
        set r [given_again $lines]
        check "S2327-W3 THE WAVEFORMS WINDOW'S AXIS MENU, WHICH IS UNDER NO MENU BAR (`Log X` of the first strip): the pick makes the strip's X scale logarithmic and the log gains the one line of the entry's own proc, which holds the value, and no setting's line; the scale put back to linear and that line given again, it is logarithmic again (the menu was built; the scale before and after the pick; the lines; put back; the replay's answer; the scale after it)" \
            [list [expr {$m ne {} && $i >= 0}] $b $a $lines $back $r [xlog $key]] \
            [list 1 0 1 [list [list wviewer::set_axis_scale $key 0 x 1]] 0 {0 1} 1]
        catch {destroy $m}
        catch {wviewer::close $key}
        catch {destroy $top}
        update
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
