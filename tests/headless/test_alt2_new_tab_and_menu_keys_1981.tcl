# test_alt2_new_tab_and_menu_keys_1981.tcl -- issue 1981 (doc/claude/issues/1981-*.md):
#
#   T*  TOGGLE VIEW (Alt-2) BELOW THE TOP LEVEL OPENS THE OTHER VIEW IN A NEW TAB. The user's
#       steps: an edit on the bench, down into a block, Alt-2. The block's symbol replaced
#       what the window showed, at the top level: the edited bench was in no window, its edit
#       only in its autosave file, and Ctrl-e said `already at top level`. Now the symbol
#       comes in a new tab; the first tab stays inside the block with the bench above it.
#       At the top level the key is as it was (in the same window).
#   W*  (pass 2) only the key's own busy mark moves with the tab in front; F* a full house
#       says so; Kf* the user's form itself (src/cadence_style_rc) is read.
#   K*  A MENU ENTRY SHOWS THE KEY THE FORM HAS FOR IT, OR NONE. A form that gives a key
#       another job with a binding on the drawing window (src/cadence_style_rc: Alt-e is
#       `Return to top`) left the old key beside the entry (File > `Open selected schematic
#       in new window` showed Alt+E). The stock form shows what it showed.
#
# Rows read what a user has after the key and after the NEXT one: which tab is in front,
# what each tab shows and at which level, the sheet, its mark, the autosave file on disk,
# and the text beside a menu entry.
# Seen red on the code before the cure: doc/claude/left_1915_batch/receipts/R8-A-fix.md.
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

set ::autosave_backup 1
set no_recent_files 1
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set scratch [test_scratch alt2_1981]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]

proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rbin {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }
proc wbin {p t} { set f [open $p w]; fconfigure $f -translation binary; puts -nonewline $f $t; close $f }

# THE FIXTURE, in the scratch folder: tb (V1, R1, x1 of blk), blk (a schematic and a symbol),
# lone (a schematic with no symbol).
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}"
set t "v {xschem version=3.4.8RC file_version=1.3}\nG {}\n"
append t "K {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\n"
append t "V {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\n"
append t "L 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\n"
append t "B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}"
wfile [file join $scratch blk.sym] $t
wfile [file join $scratch blk.sch] "$head
C {devices/iopin} 100 -100 0 0 {name=p1 lab=A}
C {devices/iopin} 100 100 0 0 {name=p2 lab=B}
C {devices/res} 100 0 0 0 {name=R1 value=1k}"
wfile [file join $scratch lone.sch] "$head
C {devices/res} 100 0 0 0 {name=R7 value=7k}"
set TBTEXT "$head
C {devices/vsource} 0 0 0 0 {name=V1 value=1}
C {devices/lab_pin} 0 -30 0 0 {name=l1 lab=IN}
C {devices/lab_pin} 0 30 0 0 {name=l2 lab=0}
C {devices/res} 200 0 0 0 {name=R1 value=1k}
C {devices/lab_pin} 200 -30 0 0 {name=l3 lab=IN}
C {devices/lab_pin} 200 30 0 0 {name=l4 lab=0}
C {colib/blk.sym} 500 0 0 0 {name=x1}
C {devices/lab_pin} 460 0 0 0 {name=la1 lab=IN}
C {devices/lab_pin} 540 0 2 0 {name=lb1 lab=0}"
wfile [file join $scratch tb.sch] $TBTEXT

set f [open [file join $scratch library.defs] w]
puts $f "DEFINE devices [file join $repo xschem_libs_newsym devices]"
puts $f "DEFINE colib $scratch"
close $f
set ::XSCHEM_LIBRARY_DEFS [file join $scratch library.defs]
set ::library_registry_defs_only 1
set ::XSCHEM_LIBRARY_PATH {}
set ::netlist_dir [file join $scratch sim]
file mkdir $::netlist_dir
set ::descend_readonly 1   ;# browse mode, as src/cadence_style_rc sets it
set TB    [file join $scratch tb.sch]
set TBB   [file join $scratch tb~.sch]
set BLK   [file join $scratch blk.sch]
set LONE  [file join $scratch lone.sch]
set ::FILE0 [rbin $TB]

proc at {} { list [xschem get currsch] [file tail [xschem get schname]] }
proc idx {nm} {
    set n [xschem get instances]
    for {set i 0} {$i < $n} {incr i} {
        if {![catch {xschem getprop instance $i name} got] && $got eq $nm} { return $i }
    }
    return -1
}
proc has {nm} { expr {[idx $nm] >= 0} }
proc baks {} { return [lsort [glob -nocomplain -directory $::scratch -tails *~*]] }
proc bakhas {nm} { if {![file exists $::TBB]} { return nofile } ; return [regexp "name=$nm\\M" [rbin $::TBB]] }
proc nwin {} { return [llength [xschem windows]] }
proc cur {} { return [xschem get current_win_path] }
proc one_window {} {
    foreach w [xschem windows] {
        set p [lindex $w 0]
        if {$p eq {.drw}} continue
        catch {xschem new_schematic switch $p {} 0}
        catch {xschem set_modify 0}
        catch {xschem new_schematic destroy $p {} 0}
    }
    catch {xschem new_schematic switch .drw {} 0}
}
proc fresh {{sheet {}}} {
    one_window
    set guard 0
    while {[xschem get currsch] > 0 && [incr guard] < 20} { xschem set_modify 0 ; xschem go_back 0 }
    xschem set_modify 0
    xschem clear force
    foreach f [glob -nocomplain -directory $::scratch *~*] { file delete -force $f }
    wbin $::TB $::FILE0
    file mtime $::TB [expr {[clock seconds] - 100}]
    set ::autosave_backup 1
    set ::descend_readonly 1
    if {$sheet eq {}} { set sheet $::TB }
    xschem load $sheet
    xschem unselect_all
    return [at]
}
proc del {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem delete ; xschem unselect_all }
proc down {nm} { xschem unselect_all ; xschem select instance [idx $nm] ; xschem descend ; xschem unselect_all ; return [at] }

# the boxes and the Command window's lines, noted
set ::BOXES {} ; set ::ANSWER cancel ; set ::SAID {}
if {[llength [info commands ::tk_messageBox]]} { rename ::tk_messageBox ::a1981_real_box }
proc tk_messageBox {args} {
    set m {} ; catch { set m [dict get $args -message] }
    lappend ::BOXES $m
    return $::ANSWER
}
if {[llength [info commands ::ciw_echo]]} { rename ::ciw_echo ::a1981_real_echo }
proc ciw_echo {args} {
    lappend ::SAID [lindex $args 0]
    catch {::a1981_real_echo {*}$args}
    return
}
# was a line that matches told to the Command window by the last key (with the action log on
# the key's own log line comes after the sentence: the rows read every line, not the last)
proc said {re} { foreach l $::SAID { if {[regexp -- $re $l]} { return 1 } } ; return 0 }
# Alt-2 as the key sends it (a key on the schematic window is a door a hand uses); without a
# display the key's proc itself
proc alt2 {} {
    set ::BOXES {} ; set ::SAID {}
    # the tabs share the one canvas .drw: a key comes from there whichever tab is in front
    if {$::GUI} { xschem callback .drw 2 400 300 50 0 0 8 ; update } else { alt2_toggle_view }
}

# ---------------------------------------------------------------------------
# T -- Toggle view below the top level
# ---------------------------------------------------------------------------
if {$GUI} {
group T {
    fresh
    del R1
    down x1
    check "T0 the bench edited (its autosave file written), then down into the block" \
        [list [at] ro=[xschem get readonly] windows=[nwin] files=[baks] file-has-R1=[bakhas R1]] \
        [list {1 blk.sch} ro=1 windows=1 files=tb~.sch file-has-R1=0]
    alt2
    set new [cur]
    set shown [at]
    set ro [xschem get readonly]
    xschem new_schematic switch .drw
    check "T1 Alt-2 inside the block: the symbol comes in a NEW TAB, read-only, in front; the first tab\
           still shows the block one level down; no box" \
        [list windows=[nwin] new-is-first=[expr {$new eq {.drw}}] new=$shown ro=$ro first=[at] boxes=[llength $::BOXES]] \
        [list windows=2 new-is-first=0 "new=0 blk.sym" ro=1 "first=1 blk.sch" boxes=0]
    check "T1.b the Command window says where it went" \
        [said {^opened .*blk.*\(read-only\) in a new tab; the first one stays inside blk\.sch$}] 1
    xschem new_schematic switch $new
    alt2
    check "T2 Alt-2 again, in the new tab: the first tab comes forward, inside the block as it was; no\
           third tab, no `Already open` box" \
        [list front=[cur] [at] windows=[nwin] boxes=[llength $::BOXES]] [list front=.drw {1 blk.sch} windows=2 boxes=0]
    alt2
    check "T3 Alt-2 once more, in the first tab: the tab that shows the symbol comes forward; no third tab" \
        [list front-is-new=[expr {[cur] eq $new}] [at] windows=[nwin] boxes=[llength $::BOXES]] \
        [list front-is-new=1 {0 blk.sym} windows=2 boxes=0]
    set busy [xschem get semaphore]
    xschem new_schematic switch .drw
    lappend busy [xschem get semaphore]
    check "T3.b no tab is left marked busy by the keys (the mark of the new tab, then of the first)" $busy {0 0}
    # Ctrl-e as the stock keys send it
    xschem callback .drw 2 400 300 101 0 0 4
    check "T4 THE NEXT ACTION in the first tab, Ctrl-e: the bench, with its edit and its mark; its autosave\
           file still holds the edit" \
        [list [at] has-R1=[has R1] mod=[xschem get modified] files=[baks] file-has-R1=[bakhas R1]] \
        [list {0 tb.sch} has-R1=0 mod=1 files=tb~.sch file-has-R1=0]
    one_window
    check "T4.b after the second tab is closed the first is as it was" \
        [list [at] has-R1=[has R1] mod=[xschem get modified]] [list {0 tb.sch} has-R1=0 mod=1]

    fresh $BLK
    alt2
    check "T5 Alt-2 at the TOP level is as it was: the symbol in the same window, no second tab" \
        [list windows=[nwin] front=[cur] [at] ro=[xschem get readonly]] [list windows=1 front=.drw {0 blk.sym} ro=1]
    check "T5.b and the Command window's line there has no word of a tab" \
        [list [said {^opened .*\(read-only\)$}] [said {new tab}]] {1 0}

    fresh $LONE
    alt2
    check "T6 a sheet with no other view: the sentence it had, nothing opened" \
        [list windows=[nwin] [at] said=[said {^no symbol view for lone$}]] [list windows=1 {0 lone.sch} said=1]
}
} else {
    group Tn {
        fresh
        del R1
        down x1
        alt2
        check "T7 without a display there are no tabs: Alt-2's proc below the top level loads in place, as\
               it did (the level is 0, the block's symbol is the sheet)" [at] {0 blk.sym}
        xschem set_modify 0
    }
    puts "skip: T0-T6 a new tab needs a display"
}

# ---------------------------------------------------------------------------
# W -- (pass 2) ONLY THE KEY'S OWN BUSY MARK MOVES. Another mark on the window (a wait: a
# campaign's `xschem wait_mark`) is not the key's. Toggle view run NOT by the key (the Command
# palette, a typed command, a script) lowers nothing: the wait's mark stays on its window, and
# the new tab is not left busy.
# F -- (pass 2) every place for a tab taken: Alt-2 inside a block says so, the cure first.
# ---------------------------------------------------------------------------
if {$GUI} {
set ::FIELD {}
if {[llength [info commands ::xschem::field_say]]} {
    rename ::xschem::field_say ::xschem::a1981_real_field_say
    proc ::xschem::field_say {short} { lappend ::FIELD $short ; return [::xschem::a1981_real_field_say $short] }
}
# Toggle view as the Command palette, a typed command or a script runs it: no key around it
proc toggle_not_by_key {} { set ::BOXES {} ; set ::SAID {} ; uplevel #0 alt2_toggle_view ; update }
group W {
    # (pass 3) a mark that is not the key's own is on the window: no tab, one sentence
    fresh ; del R1 ; down x1
    set mark [xschem wait_mark]
    set ::FIELD {}
    toggle_not_by_key
    check "W1 a wait holds the first tab busy; Toggle view NOT by the key, one level down: no tab is opened,\
           one sentence says the cure first (Command window and status line), the wait's mark stays" \
        [list windows=[nwin] front=[cur] [at] busy=[xschem get semaphore] \
              said=[said {^Close the dialog of the command under way first, or let that command end: this window is busy with it, so the symbol view of blk was not opened \(toggle view\)$}] \
              status=[regexp {^Close the dialog of the command under way first, or let it end \(toggle view\)$} [lindex $::FIELD end]]] \
        [list windows=1 front=.drw {1 blk.sch} busy=1 said=1 status=1]
    set ::FIELD {}
    alt2
    check "W4 the same wait, Alt-2 by the KEY: no tab either, the same sentence, the wait's mark stays and the\
           key's own is gone" \
        [list windows=[nwin] front=[cur] [at] busy=[xschem get semaphore] said=[said {^Close the dialog of the command under way first, }] \
              status=[llength $::FIELD]] \
        [list windows=1 front=.drw {1 blk.sch} busy=1 said=1 status=1]
    set u [xschem wait_unmark $mark]
    set a2 [xschem get semaphore]
    toggle_not_by_key
    set front [cur]
    check "W2 the wait ends: the first tab reads 0, and Toggle view NOT by the key now opens the new tab, not busy" \
        [list unmarked=$u first=$a2 windows=[nwin] new-is-first=[expr {$front eq {.drw}}] [at] new-busy=[xschem get semaphore]] \
        [list unmarked=1 first=0 windows=2 new-is-first=0 {0 blk.sym} new-busy=0]
    alt2
    check "W2.b the new tab is alive to keys: Alt-2 there brings the first tab forward" \
        [list front=[cur] [at] busy=[xschem get semaphore]] [list front=.drw {1 blk.sch} busy=0]
    one_window

    fresh ; del R1 ; down x1
    alt2
    set new [cur]
    xschem new_schematic switch .drw
    set mark [xschem wait_mark]
    toggle_not_by_key
    check "W3 two tabs, the wait's mark on the first; Toggle view NOT by the key: the mark is not lowered, and\
           the engine does not leave a busy tab (as before this issue)" \
        [list front=[cur] busy=[xschem get semaphore] [at]] [list front=.drw busy=1 {1 blk.sch}]
    set u [xschem wait_unmark $mark]
    set a [xschem get semaphore]
    xschem new_schematic switch $new
    check "W3.b the wait ends: both tabs read 0" [list $u $a [xschem get semaphore]] {1 0 0}
    one_window
}
# H -- (pass 3) THE DIALOG OF ANOTHER KEY IS OPEN. Shift+B (Properties > Edit Header/License
# text) is a key whose script waits in a dialog with no grab: the window carries that key's
# mark. Alt-2 on the canvas, one level down, then made a tab, and at the dialog's end the first
# tab was left busy for good (Ctrl-e dead, the edited bench out of reach). Now: no tab, the
# sentence; after the dialog is closed Alt-2 works.
proc header_dialog_then {script {closeat 1500}} {
    set ::hdr {}
    after 500 [list apply {{script} {
        set ::hdr [list dialog=[winfo exists .dialog] busy=[xschem get semaphore]]
        uplevel #0 $script
    }} $script]
    after $closeat { catch {destroy .dialog} }
    xschem callback .drw 2 400 300 66 0 0 1
    update
}
group H {
    fresh ; del R1 ; set ::descend_readonly 0 ; down x1
    set ::SAID {} ; set ::FIELD {} ; set ::BOXES {}
    header_dialog_then {xschem callback .drw 2 400 300 50 0 0 8}
    check "H1 the Header/License text dialog of Shift+B is open, Alt-2 on the canvas one level down, then the\
           dialog is closed: no tab was opened, the sentence was said, and the first tab is not left busy" \
        [list $::hdr windows=[nwin] front=[cur] [at] busy=[xschem get semaphore] \
              said=[said {^Close the dialog of the command under way first, }] status=[llength $::FIELD]] \
        [list {dialog=1 busy=1} windows=1 front=.drw {1 blk.sch} busy=0 said=1 status=1]
    xschem callback .drw 2 400 300 101 0 0 4
    check "H2 THE NEXT ACTION in the first tab, Ctrl-e: the bench, with its edit and its mark" \
        [list [at] has-R1=[has R1] mod=[xschem get modified]] [list {0 tb.sch} has-R1=0 mod=1]
    one_window
    fresh ; del R1 ; set ::descend_readonly 0 ; down x1
    header_dialog_then {xschem callback .drw 2 400 300 50 0 0 8}
    alt2
    set new [cur] ; set shown [at]
    xschem new_schematic switch .drw
    set busy [xschem get semaphore]
    xschem callback .drw 2 400 300 101 0 0 4
    check "H3 the cure the sentence names, followed: the dialog closed, Alt-2 again: the symbol comes in a new\
           tab; then Ctrl-e in the first tab reaches the bench with its edit" \
        [list windows=[nwin] new-is-first=[expr {$new eq {.drw}}] "new=$shown" first-busy=$busy [at] has-R1=[has R1] mod=[xschem get modified]] \
        [list windows=2 new-is-first=0 "new=0 blk.sym" first-busy=0 {0 tb.sch} has-R1=0 mod=1]
    one_window

    # a key inside a key: the outer key's script waits with the event loop open, Alt-2 is
    # pressed during the wait; when the outer script goes on, the engine's word about ITS mark
    # still stands
    fresh
    rename ::update_schematic_header ::a1981_real_header
    proc ::update_schematic_header {} {
        set ::w0 [expr {[info exists ::key_mark_win] ? $::key_mark_win : {none}}]
        after 60 {xschem callback .drw 2 400 300 50 0 0 8}
        after 500 {set ::a1981_tcw 1}
        vwait ::a1981_tcw
        set ::w1 [expr {[info exists ::key_mark_win] ? $::key_mark_win : {none}}]
    }
    set ::w0 ? ; set ::w1 ?
    xschem callback .drw 2 400 300 66 0 0 1
    update
    rename ::update_schematic_header {} ; rename ::a1981_real_header ::update_schematic_header
    check "B3 a key whose script waits, Alt-2 pressed during the wait: the outer key's ::key_mark_win stands\
           before the wait and after the inner key's end, and is gone after the outer key; no mark is left" \
        [list before=$::w0 after=$::w1 now=[info exists ::key_mark_win] busy=[xschem get semaphore]] \
        [list before=.drw after=.drw now=0 busy=0]
}
group F {
    fresh ; del R1 ; down x1
    for {set i 0} {$i < 60} {incr i} {
        set n0 [nwin]
        catch {xschem new_schematic create {} {} 0}
        if {[nwin] == $n0} break
    }
    xschem new_schematic switch .drw
    set full [nwin]
    set ::FIELD {}
    alt2
    set line {} ; foreach l $::SAID { if {[string match {Close a tab*} $l]} { set line $l } }
    puts "said (Command window): $line"
    puts "said (status line):    [lindex $::FIELD end]"
    check "F1 every place for a tab or window is taken: Alt-2 inside the block opens nothing and says one\
           sentence, the cure first, in the Command window and on the status line; the first tab is as it was" \
        [list full=[expr {$full > 2}] windows-same=[expr {[nwin] == $full}] front=[cur] [at] busy=[xschem get semaphore] \
              said=[regexp {^Close a tab or window first: all [0-9]+ are in use, so the symbol view of blk has no tab to open in \(toggle view\)$} $line] \
              status=[regexp {^Close a tab or window first: all [0-9]+ are in use \(toggle view\)$} [lindex $::FIELD end]]] \
        [list full=1 windows-same=1 front=.drw {1 blk.sch} busy=0 said=1 status=1]
    # the cure the sentence names, followed: one tab closed, Alt-2 again
    set last [lindex [lindex [xschem windows] end] 0]
    catch {xschem new_schematic switch $last {} 0}
    catch {xschem set_modify 0}
    catch {xschem new_schematic destroy $last {} 0}
    xschem new_schematic switch .drw
    set n1 [nwin]
    alt2
    check "F2 the cure followed (one tab closed, Alt-2 again): the symbol comes in a new tab" \
        [list closed=[expr {$n1 == $full - 1}] windows=[expr {[nwin] == $full}] front-is-first=[expr {[cur] eq {.drw}}] [at]] \
        [list closed=1 windows=1 front-is-first=0 {0 blk.sym}]
    one_window
    xschem callback .drw 2 400 300 101 0 0 4
    check "F3 THE NEXT ACTION in the first tab, Ctrl-e: the bench with its edit and its mark" \
        [list [at] has-R1=[has R1] mod=[xschem get modified]] [list {0 tb.sch} has-R1=0 mod=1]
}
if {[llength [info commands ::xschem::a1981_real_field_say]]} {
    rename ::xschem::field_say {} ; rename ::xschem::a1981_real_field_say ::xschem::field_say
}
} else {
    puts "skip: W1-W4 H1-H3 B3 F1-F3 tabs need a display"
}

# ---------------------------------------------------------------------------
# K -- the key a menu entry shows
# ---------------------------------------------------------------------------
group K {
    check "K0.a an accelerator text names a key: a letter's case carries Shift" \
        [list [menukeys::parse Alt+E] [menukeys::parse Ctrl+Shift+X] [menukeys::parse I] [menukeys::parse Shift-X] \
              [menukeys::parse {Alt+Shift+Right Butt.}] [menukeys::parse {}] [menukeys::parse Ctrl+2]] \
        [list {Alt e} {Control X} {{} i} {{} X} {} {} {Control 2}]
    check "K0.b a binding's sequence names the same key, in Tk's long and short spelling" \
        [list [menukeys::of_seq <Alt-Key-e>] [menukeys::of_seq <Control-Shift-Key-X>] [menukeys::of_seq i] \
              [menukeys::of_seq X] [menukeys::of_seq <KeyPress>] [menukeys::of_seq <Alt-KeyPress>] \
              [menukeys::of_seq <Button-1>] [menukeys::of_seq <Control-Key-y>]] \
        [list {Alt e} {Control X} {{} i} {{} X} {} {} {} {Control y}]
    check "K0.c a key is shown as the menus spell keys" \
        [list [menukeys::text {Control y}] [menukeys::text {{Alt Control} X}] [menukeys::text {{} i}]] \
        [list Ctrl+Y Ctrl+Alt+Shift+X I]
    check "K0.d what a key runs is compared without what wraps it" \
        [list [menukeys::plain {by_hand {form::open}; break}] [menukeys::plain {menu_action_logged open_sub_schematic}] \
              [menukeys::plain "xschem  descend_symbol;           break"]] \
        [list form::open open_sub_schematic {xschem descend_symbol}]
    check "K0.e the key one entry shows: left alone when the form does not touch the key; none when the\
           form gave the key another job; the form's own key for the entry's command when it has one" \
        [list [menukeys::for_entry Alt+E {menu_action_logged open_sub_schematic} {}] \
              [menukeys::for_entry Alt+E {menu_action_logged open_sub_schematic} [dict create {Alt e} form::top]] \
              [menukeys::for_entry I {xschem descend_symbol} [dict create {{} i} {xschem create_instance} {Control y} {xschem descend_symbol}]] \
              [menukeys::for_entry Alt+E {menu_action_logged open_sub_schematic} [dict create {Alt e} open_sub_schematic]]] \
        [list Alt+E {} Ctrl+Y Alt+E]
}
if {$GUI} {
proc entries {m} {
    set out {}
    if {![winfo exists $m] || [winfo class $m] ne {Menu}} { return $out }
    set last [$m index end]
    if {$last eq {none} || $last eq {}} { return $out }
    for {set i 0} {$i <= $last} {incr i} {
        set t [$m type $i]
        if {$t eq {cascade}} { set out [concat $out [entries [$m entrycget $i -menu]]] ; continue }
        if {$t ni {command checkbutton radiobutton}} continue
        lappend out [list [$m entrycget $i -label] [$m entrycget $i -accelerator]]
    }
    return $out
}
proc accels {} { return [entries .menubar] }
proc acc_of {label} { foreach e [accels] { if {[lindex $e 0] eq $label} { return [lindex $e 1] } } ; return NOENTRY }
group Km {
    fresh
    set stock [accels]
    check "K1.a the stock menus show keys (the rows below stand on these three)" \
        [list [acc_of {Open selected schematic in new window}] [acc_of {Push symbol}] [acc_of Pop]] \
        [list Alt+E I Ctrl+E]
    catch {menukeys::follow_all}
    check "K1.b THE STOCK FORM SHOWS WHAT IT SHOWED: after the walk every entry has the key it had" \
        [expr {[accels] eq $stock}] 1

    # a form: Alt-e goes to the top, i places an instance, Ctrl-y goes down into the symbol,
    # Ctrl-e goes up through a proc of the form
    proc ::form1981_top {} {}
    proc ::form1981_up {} {}
    bind .drw <Alt-Key-e>     {form1981_top; break}
    bind .drw <Key-i>         {xschem create_instance; break}
    bind .drw <Control-Key-y> {xschem descend_symbol; break}
    bind .drw <Control-Key-e> {form1981_up; break}
    catch {menukeys::follow_all}
    check "K2 the form gave Alt-e another job: File > `Open selected schematic in new window` shows no key" \
        [acc_of {Open selected schematic in new window}] {}
    check "K3 the form moved `go down into the symbol` from i to Ctrl-y: Edit > `Push symbol` shows Ctrl+Y" \
        [acc_of {Push symbol}] Ctrl+Y
    check "K4.a Ctrl-e runs a proc of the form that the form's table does not name: Edit > `Pop` shows no key" \
        [acc_of Pop] {}
    set ::menukeys::same(form1981_up) {{xschem go_back}}
    catch {menukeys::follow_all}
    check "K4.b the form's table names that proc as the entry's job: Edit > `Pop` shows Ctrl+E again" \
        [acc_of Pop] Ctrl+E
    set changed 0
    foreach a $stock b [accels] { if {$a ne $b} { incr changed } }
    check "K5 nothing else moved: the entries whose text differs from the stock form's" $changed 2

    # a new tab's canvas takes the form's keys (clone_canvas_bindings): the menus are right there too
    xschem new_schematic create {} $LONE 0
    check "K6 with a second tab open the three entries read the same" \
        [list [acc_of {Open selected schematic in new window}] [acc_of {Push symbol}] [acc_of Pop]] \
        [list {} Ctrl+Y Ctrl+E]
    one_window

    foreach s {<Alt-Key-e> <Key-i> <Control-Key-y> <Control-Key-e>} { bind .drw $s {} }
    unset -nocomplain ::menukeys::same(form1981_up)
    catch {menukeys::follow_all}
    check "K7 the form's keys taken away again: every entry shows the stock key" [expr {[accels] eq $stock}] 1
    rename ::form1981_top {} ; rename ::form1981_up {}
}
# (pass 2) THE USER'S FORM ITSELF: src/cadence_style_rc read as the start reads a --script file,
# then the walk the start makes after it. Last group of the suite: the form's keys stay bound.
proc entries3 {m} {
    set out {}
    if {![winfo exists $m] || [winfo class $m] ne {Menu}} { return $out }
    set last [$m index end]
    if {$last eq {none} || $last eq {}} { return $out }
    for {set i 0} {$i <= $last} {incr i} {
        set t [$m type $i]
        if {$t eq {cascade}} { set out [concat $out [entries3 [$m entrycget $i -menu]]] ; continue }
        if {$t ni {command checkbutton radiobutton}} continue
        lappend out [list [$m entrycget $i -label] [$m entrycget $i -accelerator] [$m entrycget $i -command]]
    }
    return $out
}
group Kf {
    one_window ; fresh
    set rc [file join $::XSCHEM_SHAREDIR cadence_style_rc]
    uplevel #0 [list source $rc]
    catch {menukeys::follow_all}
    update
    set want [list {Open selected schematic in new window} {} {Clear Schematic} {} {Clear Symbol} {} \
                   {Open last closed} {} {Save as symbol} {} Cut {} {Push symbol} Ctrl+Y {Draw crosshair} {} \
                   {No XCopyArea drawing model} {} {Set line width} {} \
                   {Highlight net-pin mismatches on sel. instances} {} {Send highlighted nets to viewer} {} \
                   Pop Ctrl+E {Edit with editor} Shift+Q]
    set got {}
    foreach {l k} $want { lappend got $l [acc_of $l] }
    check "Kf1 the user's form (src/cadence_style_rc, read as the start reads it): the twelve entries whose key\
           the form gave another job show the form's key or none; Pop and Edit with editor keep theirs" $got $want
    set keys {} ; catch {set keys [menukeys::form_keys .drw]}
    set wrong {} ; set shown 0 ; set bound 0
    foreach e [entries3 .menubar] {
        lassign $e l a c
        set k {} ; catch {set k [menukeys::parse $a]}
        if {$k eq {}} continue
        incr shown
        if {![dict exists $keys $k]} continue
        incr bound
        if {![menukeys::does [dict get $keys $k] [menukeys::plain $c]]} { lappend wrong "$l ($a)" }
    }
    check "Kf2 every key a menu entry shows, against what that key is bound to in this form: no entry shows a\
           key the form gave another job (and the form does bind some of the keys shown)" \
        [list wrong=$wrong some-bound=[expr {$bound > 0}] many-shown=[expr {$shown > 50}]] [list wrong= some-bound=1 many-shown=1]
    check "Kf3 what the keys of three changed entries run in this form: Alt-e, Ctrl-y, i" \
        [list [menukeys::plain [bind .drw <Alt-Key-e>]] [menukeys::plain [bind .drw <Control-Key-y>]] [menukeys::plain [bind .drw i]]] \
        [list cadence::return_to_top {xschem descend_symbol} {xschem create_instance}]
}
} else {
    puts "skip: K1-K7 Kf1-Kf3 the menus exist only with a display"
}

rename ::tk_messageBox {}
if {[llength [info commands ::a1981_real_box]]} { rename ::a1981_real_box ::tk_messageBox }
rename ::ciw_echo {}
if {[llength [info commands ::a1981_real_echo]]} { rename ::a1981_real_echo ::ciw_echo }
fresh
xschem set_modify 0
xschem clear force
foreach f [glob -nocomplain -directory $scratch *~*] { file delete -force $f }

if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
} else {
    puts "RESULT: $fail FAILED ($npass passed)"
}
flush stdout
exit [expr {$fail == 0 ? 0 : 1}]
