# new_tab_doors_fixture_2109.tcl -- the helpers shared by the four suites of issues 2109 to
# 2112 (the doors into a new tab or window): test_open_asks_already_open_once_2109.tcl,
# test_door_refuses_while_another_command_waits_2110.tcl,
# test_descend_command_says_why_when_busy_2111.tcl and
# test_typed_load_new_window_unreadable_2112.tcl. Sourced after scratch.tcl and
# way_down_fixture_1956.tcl (the bench tb with the block x1 of blk). Not a suite of its own.

set BLK [file join $scratch blk.sch]
set OTH [file join $scratch oth.sch]
wfile $OTH "$head
C {devices/res} 100 0 0 0 {name=R1 value=1k}
C {devices/res} 300 160 0 0 {name=R3 value=2k}"
proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
proc sel {nm} { xschem unselect_all ; xschem select instance [idx $nm] }
proc cur {} { xschem get current_win_path }
proc upd {} { if {$::GUI} { update } }
proc to {w} { xschem new_schematic switch $w ; upd }
# what the Command window was told: every line given to it
set ::said {}
if {[llength [info commands ::ciw_echo]]} { rename ::ciw_echo ::ciw_echo_d2109 }
proc ::ciw_echo {line {tag {}}} { lappend ::said $line ; return }
proc said {pat} { return [llength [lsearch -all -regexp $::said $pat]] }
# every box that asks is counted; `Already open` is answered with ::aoq; an alert's text is kept
set ::asked 0 ; set ::aoq ok ; set ::boxes 0 ; set ::alerts {}
if {[llength [info commands ::already_open_question]]} { rename ::already_open_question ::already_open_question_d2109 }
proc ::already_open_question {args} { incr ::asked ; return $::aoq }
foreach b {alert_ tk_messageBox} {
    if {[info commands $b] ne {}} { rename $b ${b}_d2109 }
}
proc alert_ {args} { incr ::boxes ; lappend ::alerts [string map [list "\n\n" { } "\n" { }] [lindex $args 0]] ; return 1 }
proc tk_messageBox {args} { incr ::boxes ; return ok }
set ::BG {}
if {$GUI} { proc ::bgerror {msg} { lappend ::BG $msg ; puts "note: a background error: [string range $msg 0 200]" } }
proc quiet {} {
    catch {xschem statusmsg { }}
    set ::said {} ; set ::asked 0 ; set ::boxes 0 ; set ::alerts {} ; set ::autosave_failed_said {}
    set ::descend_refused_msg {} ; set ::descend_refused_brief {} ; set ::load_refused_said {}
}
proc sline {} {
    set t {}
    if {$::GUI} { catch {set t [[xschem get top_path].statusbar.1 cget -text]} } \
    else { catch {set t [xschem get statusmsg]} }
    return [string trim $t]
}
# the bench as a refusal must leave it: the tab in front, level and sheet, devices, `*`, what
# is selected, the count of tabs, the autosave file's bytes and time, what stands beside it
proc bak {} {
    if {![file exists $::TBB]} { return nofile }
    return [list [rbin $::TBB] [exec stat -c %y $::TBB]]
}
proc stands {} {
    list [cur] [at] [xschem get instances] [xschem get modified] [xschem selected_set] \
         [llength [xschem windows]] [bak] [beside]
}
proc tabs_gone {w0} {
    foreach {w name} [xschem tab_list] {
        if {$w eq $w0} continue
        if {[catch {xschem new_schematic switch $w}] || [cur] ne $w} continue
        set g 0
        while {[xschem get currsch] > 0 && [incr g] < 20} { xschem set_modify 0 ; xschem go_back 0 }
        xschem set_modify 0
        catch {xschem new_schematic destroy $w {}} ; upd
    }
    catch {xschem new_schematic switch $w0} ; upd
}
# the session log's lines that are no comment (the viewer's window reports are comments)
set LOG {} ; catch {set LOG [xschem get actionlog_filename]}
proc loglines {} {
    if {$::LOG eq {}} { return {} }
    set f [open $::LOG r] ; set d [read $f] ; close $f
    set o {}
    foreach ln [split [string trimright $d \n] \n] { if {![string match {#*} $ln]} { lappend o $ln } }
    return $o
}
# the session log's comment lines that say a typed line did not run
proc logdeclined {from} {
    if {$::LOG eq {}} { return {} }
    set f [open $::LOG r] ; set d [read $f] ; close $f
    set o {}
    foreach ln [lrange [split [string trimright $d \n] \n] $from end] { if {[string match {# declined: *} $ln]} { lappend o $ln } }
    return $o
}
proc logcount {} {
    if {$::LOG eq {}} { return 0 }
    set f [open $::LOG r] ; set d [read $f] ; close $f
    return [llength [split [string trimright $d \n] \n]]
}
# a part of the session log as it was written (from a size noted before a press), and that
# part given back to the editor as Tools > Replay action log gives a log back
proc logsize {} { if {$::LOG eq {}} { return 0 } ; return [file size $::LOG] }
proc logslice {from} {
    if {$::LOG eq {}} { return {} }
    return [string range [rbin $::LOG] $from end]
}
proc replay_slice {seg} {
    set p [file join $::scratch seg_replay.log]
    set f [open $p w] ; fconfigure $f -translation binary ; puts -nonewline $f $seg ; close $f
    set ok [replay_action_log_run $p]
    file delete -force $p
    return $ok
}
# THE STATE OF THE CARDS: a dialog of another command waits in the window in front, and a door
# is pressed while it waits. `opener` puts the dialog up and waits in it (Shift+B, the key
# whose dialog `Text input` waits inside the key; Tools > Insert text, a menu's command);
# `doors` are run one after the other from the event loop of that wait, each by the script
# ::wd_each; the dialog is then closed. Polled with a bound, never a fixed wait.
proc wd_poll {} {
    if {$::wd_did ne {}} { return }
    if {[winfo exists .dialog]} {
        set ::wd_did BUSY
        if {[catch {uplevel #0 $::wd_script} e]} { set ::wd_did "RAISED:$e" } else { set ::wd_did done }
        catch {destroy .dialog}
        return
    }
    if {[clock milliseconds] - $::wd_t0 < 20000} { after 30 wd_poll } else { set ::wd_did TIMEOUT }
}
proc while_dialog {opener script} {
    set ::wd_did {} ; set ::wd_t0 [clock milliseconds] ; set ::wd_script $script
    after 30 wd_poll
    catch {uplevel #0 $opener}
    upd
    if {$::wd_did eq {}} { set ::wd_did NOFORM }
    catch {destroy .dialog}
    return $::wd_did
}
# a pick of the menu bar as the menu makes it: the entry's own command, through the wrapper of
# every menu pick (the File menu's door is `menu_action_logged open_sub_schematic` there,
# File > Open and Tools > Insert text are the bare commands)
proc menu_pick {top label} {
    if {![winfo exists .menubar]} { return no-menu-bar }
    set n [.menubar index end]
    for {set i 0} {$i <= $n} {incr i} {
        if {[.menubar type $i] ne {cascade} || [.menubar entrycget $i -label] ne $top} continue
        set m [.menubar entrycget $i -menu]
        catch {uplevel #0 [$m cget -postcommand]}
        set k [$m index end]
        for {set j 0} {$j <= $k} {incr j} {
            if {[$m type $j] ne {command} || [$m entrycget $j -label] ne $label} continue
            $m invoke $j
            return picked
        }
    }
    return no-entry
}
set KEYB {xschem callback .drw 2 300 300 66 0 0 1}   ;# Shift+B: the dialog `Text input`
set BUSY_CIW {^Close the dialog of the command under way first, or let that command end: this window is busy with it, so nothing was opened}
# a line typed in the Command window itself, Return pressed (a session started with --pipe
# is a script's: the mark of that start is off while the line is typed)
proc ciw_type {cmd} {
    if {![winfo exists .ciw.c.e]} { catch {ciw_create} ; update }
    set e .ciw.c.e
    if {![winfo exists $e]} { return no-command-window }
    set had [info exists ::cli_opt_pipe] ; if {$had} { set p0 $::cli_opt_pipe }
    set ::cli_opt_pipe 0
    catch {raise .ciw} ; focus -force $e ; update
    $e delete 1.0 end
    $e insert end $cmd
    set n [llength $::ciw_history]
    event generate $e <KeyPress> -keysym Return
    event generate $e <KeyRelease> -keysym Return
    update
    set how typed
    if {[llength $::ciw_history] == $n} { ciw_exec ; set how typed-and-run-by-its-proc }
    if {$had} { set ::cli_opt_pipe $p0 } else { unset -nocomplain ::cli_opt_pipe }
    return $how
}
