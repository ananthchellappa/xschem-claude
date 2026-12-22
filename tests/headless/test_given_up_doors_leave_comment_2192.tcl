# test_given_up_doors_leave_comment_2192.tcl -- issue 2192 (doc/claude/issues/2192-*.md; the
# card `doors-given-up-or-refused-that-still-leave-a-live-line-in-the-session-log`, answered
# `repair`, its two free doors, and the two lines F1 and F2 of the rehearsal).
#
# Before: a door of a menu that was given up at its form, or refused, logged nothing itself,
# and the wrapper of the menu pick then wrote the door's own live line. A replay of the log
# ran that line: it waited at the Load form (File > Open given up there: `xschem load`), at
# the form `Save As` (File > Save as given up: `xschem saveas`), at the form `Enter text`
# (Properties > Edit, View or Edit with editor refused while the text's form was up: `xschem
# edit_prop`, `xschem view_prop`, `xschem edit_vi_prop`), or it opened a tab the session never
# had (File > Open selected schematic in new window refused at a full house or for a selection
# with no block: `open_sub_schematic`). Now each of these writes the comment of a door that
# did nothing, `# declined: <the door's line>`, through the one rule door_press_declined
# (src/xschem.tcl): only where the wrapper's own command IS the door.
#
#   R2192-U*  every arm: the rule that tells the door's own line; the refused door answers
#             as before and raises nothing where no display is
#   R2192-L*  the session log (a session started with --logdir, a display): each door's
#             comment; the lines that stay live (a typed line of two commands, a key, a
#             second door that was NOT refused); the road replayed in a FRESH xschem
#   R2192-Y*  the same arm (with row L2b): File > Open on an EDITED bench whose `save
#             file?` is answered Yes. The save is a line of its own (`xschem save`), written
#             before the Load form, so the comment of the form given up is true and a file
#             chosen is saved to first. Each of these rows is read at the END of the log
#             given again in a fresh xschem on a fresh copy of the bench: the file written,
#             no `*`, no box, no form. Row Y4 reads the session alone: a typed line that did
#             work first and ends in the door has its first commands written live, then the
#             save's line (issue 2232; the end of that log given again is that issue's row Y2)
#   R2192-D*  the same arm: the doors DONE keep their live line with the file's name; the
#             REAL forms left by Escape and by their close button; other spellings typed
#
# Seen red on the code before the cure: doc/claude/left_1915_batch/receipts/R12-R-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name given_up_doors_2192
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] new_tab_doors_fixture_2109.tcl]

set tabs0 0 ; catch {set tabs0 $::tabbed_interface}
set ::tabbed_interface 1
if {$GUI} { catch {setup_tabbed_interface} ; update }

# the bench with one text on it (the form `Enter text` is the text's) and a property of the
# sheet's own (its form is another one, and `View data` shows it)
set TBT [file join $scratch tbt.sch]
wfile $TBT "[string map [list "\nS {}\n" "\nS {GLOBAL_A}\n"] [string trimright $TB0 \n]]\nT {ALPHA} 100 -260 0 0 0.4 0.4 {}"
proc freshT {} { fresh ; xschem load $::TBT ; xschem unselect_all ; upd }

# where a session ended: every tab's level, sheet, devices, `*` and wires, and the tab in front
set ENDSTATE {
proc endstate2192 {} {
    set here [xschem get current_win_path] ; set r {}
    foreach {w name} [xschem tab_list] {
        if {[catch {xschem new_schematic switch $w}]} continue
        catch {update}
        set nm {} ; set n [xschem get instances]
        for {set i 0} {$i < $n} {incr i} { lappend nm [xschem getprop instance $i name] }
        lappend r [list $w [xschem get currsch] [file tail [xschem get schname]] [lsort $nm] [xschem get modified] [xschem get wires] [xschem get texts]]
    }
    catch {xschem new_schematic switch $here} ; catch {update}
    return [list tabs [xschem get ntabs] front $here sheets $r]
}
}
eval $ENDSTATE
proc live {seg} {
    set o {}
    foreach l [split [string trim $seg] \n] { if {[string index $l 0] ne {#} && [string trim $l] ne {}} { lappend o $l } }
    return $o
}
proc comments {seg pat} {
    set o {}
    foreach l [split [string trim $seg] \n] { if {[string match $pat $l]} { lappend o $l } }
    return $o
}
proc L {cmd} { set rc [catch {menu_action_logged $cmd} e] ; upd ; if {$rc} { puts "note: step {$cmd} raised: [string range $e 0 120]" ; incr ::l_raised } }

# the forms of the doors, stood in for: each call is noted, and the form is given up (it
# answers no name) unless the row says otherwise. `save file?` is answered by ::asksave.
# With ::real_forms on the REAL form comes up (rows D2).
set ::forms {} ; set ::form_gives {} ; set ::saveas_gives {} ; set ::asksave {} ; set ::saveasked 0 ; set ::real_forms 0
if {[llength [info commands ::load_file_dialog]]} { rename ::load_file_dialog ::load_file_dialog_r2192 }
proc ::load_file_dialog {args} { lappend ::forms load ; if {$::real_forms} { return [::load_file_dialog_r2192 {*}$args] } ; return $::form_gives }
if {[llength [info commands ::save_as_cellview_dialog]]} { rename ::save_as_cellview_dialog ::save_as_cellview_dialog_r2192 }
proc ::save_as_cellview_dialog {args} { lappend ::forms saveas ; if {$::real_forms} { return [::save_as_cellview_dialog_r2192 {*}$args] } ; return $::saveas_gives }
if {[llength [info commands ::ask_save]]} { rename ::ask_save ::ask_save_r2192 }
proc ::ask_save {args} { incr ::saveasked ; return $::asksave }
# a full house, where the row says so (the door's own count otherwise)
set ::house 0
if {[llength [info commands ::hi_descend_house_full]]} { rename ::hi_descend_house_full ::hi_descend_house_full_r2192 }
proc ::hi_descend_house_full {} { if {$::house} { return 1 } ; return [::hi_descend_house_full_r2192] }
proc press {script} {
    set ::forms {} ; set ::saveasked 0
    set rc [catch {uplevel #0 $script} r]
    upd
    if {$rc} { puts "note: press {$script} raised: [string range $r 0 160]" }
    return $rc
}

# ---- every arm ----
group U {
    set got {}
    foreach {text line} {
        {xschem load} {xschem load}
        {xschem load -gui} {xschem load}
        {xschem load ;# a look} {xschem load}
        {xschem load_new_window} {xschem load}
        {xschem save} {xschem saveas}
        {xschem saveas {} symbol} {xschem saveas}
        {xschem wire 0 0 10 10 ; xschem load} {xschem load}
        {source /tmp/a.tcl} {xschem load}
        {quit_xschem} {quit_xschem}
        {::quit_xschem force} {quit_xschem}
        {xschem edit_prop} {xschem edit_prop}
        {xschem view_prop} {xschem edit_prop}
        {} {xschem load}
    } {
        set a ? ; catch {set a [door_line_is $text $line]}
        lappend got $a
    }
    check "R2192-U1 THE RULE THAT TELLS THE DOOR'S OWN LINE (door_line_is): one command, and its first words are the door's (the door itself; with a word behind it; with a comment behind it; another command that begins alike; `save` for `saveas`; `saveas` with its words; a line of two commands; a `source`; a door of one word; the same with `::` and a word; `edit_prop`; `view_prop` for `edit_prop`; nothing)" \
        $got {1 1 1 0 0 1 0 0 1 1 1 0 0}

    # the refused door answers as before, on every arm
    fresh ; quiet ; set n0 [llength [xschem windows]]
    xschem unselect_all ; xschem select wire 0
    set rc [catch {open_sub_schematic} r] ; upd
    check "R2192-U2 `open_sub_schematic` WITH A SELECTION THAT HAS NO BLOCK (a wire): refused as before, nothing raised (raised; the answer; windows made; the sentence said; level and sheet; `*`)" \
        [list $rc $r [expr {[llength [xschem windows]] - $n0}] [said {^Open in new window: select an instance to descend into}] [at] [xschem get modified]] \
        [list 0 0 0 1 {0 tb.sch} 0]
    fresh ; quiet ; sel x1 ; set ::house 1
    set rc [catch {open_sub_schematic} r] ; upd
    set ::house 0
    check "R2192-U3 THE SAME DOOR AT A FULL HOUSE, the block selected: refused as before, nothing raised, the block still selected (raised; the answer; windows made; the sentence said; what is selected; `*`)" \
        [list $rc $r [expr {[llength [xschem windows]] - $n0}] [said {^Open in new window: could not open a new window or tab}] [lindex [xschem selected_set] 0] [xschem get modified]] \
        [list 0 0 0 1 x1 0]
    xschem unselect_all
}

# a FRESH xschem: the bench on its start line, the part of the log replayed, the end written.
# Every form a replayed line asks is counted and given up: the two stood in for, and any
# window `.dialog` (the form `Enter text`), which a poll counts and closes.
proc fresh_replay {seg bench {nogui 0}} {
    set out [file join $::scratch fresh.out]
    set pr  [file join $::scratch fresh_probe.tcl]
    set rc  [file join $::scratch fresh_rc]
    set sg  [file join $::scratch fresh_seg.log]
    file delete -force $out
    set f [open $sg w] ; fconfigure $f -translation binary ; puts -nonewline $f $seg ; close $f
    wfile $rc "set XSCHEM_LIBRARY_DEFS {$::XSCHEM_LIBRARY_DEFS}\nset library_registry_defs_only 1\nset XSCHEM_LIBRARY_PATH {}\nset no_recent_files 1\nset startup_quiz 0\nset autosave_backup 1\nset tabbed_interface 1\nset netlist_dir {$::netlist_dir}"
    wfile $pr [string map [list @OUT@ $out @SEG@ $sg @END@ $::ENDSTATE] {
@END@
set ::f2said {} ; set ::f2forms {} ; set ::f2boxes 0 ; set ::f2dialogs 0 ; set ::f2done 0
catch {rename ::ciw_echo ::ciw_echo_f2}
proc ::ciw_echo {line {tag {}}} { lappend ::f2said $line ; return }
catch {rename ::load_file_dialog ::load_file_dialog_f2}
proc ::load_file_dialog {args} { lappend ::f2forms load ; return {} }
catch {rename ::save_as_cellview_dialog ::save_as_cellview_dialog_f2}
proc ::save_as_cellview_dialog {args} { lappend ::f2forms saveas ; return {} }
foreach b {alert_ tk_messageBox} { catch {rename ::$b ::${b}_f2} }
proc ::alert_ {args} { incr ::f2boxes ; return 1 }
proc ::tk_messageBox {args} { incr ::f2boxes ; return cancel }
catch {rename ::ask_save ::ask_save_f2}
proc ::ask_save {args} { incr ::f2boxes ; return {} }
proc f2poll {} {
    if {$::f2done} { return }
    if {[llength [info commands winfo]] && [winfo exists .dialog]} { incr ::f2dialogs ; catch {destroy .dialog} }
    after 100 f2poll
}
# the other boxes a replayed line can ask (`Already open`, the form `Input number`): counted
catch {rename ::already_open_question ::already_open_question_f2}
proc ::already_open_question {args} { incr ::f2boxes ; return ok }
catch {rename ::input_line ::input_line_f2}
proc ::input_line {args} { incr ::f2boxes ; return {} }
proc f2go {} {
    set ok {} ; set rc [catch {set ok [replay_action_log_run {@SEG@}]} e]
    set ::f2done 1
    catch {update}
    set f [open {@OUT@} w]
    puts $f [list answer $ok raised $rc stopped [llength [lsearch -all -glob $::f2said {*STOPPED*}]] forms $::f2forms dialogs $::f2dialogs boxes $::f2boxes end [endstate2192]]
    close $f
    foreach {w name} [xschem tab_list] { catch {xschem new_schematic switch $w ; xschem set_modify 0} }
    catch {xschem exit closewindow force}
    exit
}
if {[info exists ::has_x] && $::has_x && [llength [info commands winfo]]} { after 100 f2poll ; after 300 f2go } else { f2go }
}]
    set more {} ; if {$nogui} { set more --nogui }
    catch {exec timeout 150 [info nameofexecutable] {*}$more --nolog --rcfile $rc --script $pr $bench >& [file join $::scratch fresh.log]}
    set r nofile
    if {[file exists $out]} { set r [string trim [rbin $out]] }
    file delete -force $out $pr $rc $sg [file join $::scratch fresh.log]
    return $r
}

group L {
    if {!$GUI || $LOG eq {}} {
        puts "skip: R2192-L1 R2192-L2 R2192-L2b R2192-L3 R2192-L4 R2192-L4b R2192-L5 R2192-L6 R2192-L6b R2192-L7 R2192-L8 R2192-L9 R2192-L10 R2192-L11 R2192-L12 R2192-L13 R2192-L13b R2192-Y2 R2192-Y3 R2192-Y4 R2192-Y5 R2192-Y6 R2192-Y7 R2192-Y8 R2192-D1 R2192-D2 R2192-D3 the session log is not open on this run (it runs with --logdir, with a display)"
    } else {
        # the helpers of the rows that give a log again in a FRESH xschem on a FRESH COPY of
        # the bench (the file as the fixture wrote it): the bench's edit is made through the
        # wrapper, so that it is in the log
        proc edit_logged {} { L {xschem unselect_all} ; L "xschem select instance [idx RD]" ; L {xschem delete} ; L {xschem unselect_all} }
        proc put_bench {text} { set f [open $::TB w] ; fconfigure $f -translation binary ; puts -nonewline $f $text ; close $f }
        proc unt {s} { regsub -all {untitled(-[0-9]+)?\.sch} $s untitled.sch s ; return $s }
        # the replay's answer; raised; `replay STOPPED` lines; the forms asked; forms `.dialog`;
        # boxes; the end is the session's; the bench's file is the session's
        proc again_on_fresh_copy {seg end0 sessfile} {
            put_bench $::TB0
            set fr [fresh_replay $seg $::TB]
            set now [rbin $::TB]
            put_bench $::TB0
            set got {} ; set frend {} ; catch {set frend [dict get $fr end]}
            catch {set got [list [dict get $fr answer] [dict get $fr raised] [dict get $fr stopped] [dict get $fr forms] [dict get $fr dialogs] [dict get $fr boxes] [expr {[unt $frend] eq [unt $end0]}] [expr {$now eq $sessfile}]]}
            if {[lrange $got end-1 end] ne {1 1}} { puts "note: session end {$end0} log given again {$fr} the file is the session's [expr {$now eq $sessfile}]" }
            return $got
        }
        set AGAIN {the log given again in a fresh xschem on a fresh copy of the bench: its answer; raised; `replay STOPPED` lines; forms asked; forms `.dialog`; boxes; it ends where the session ended, tab by tab, with no `*`; the bench's file is the one the session wrote}
        proc tail_of {seg n} { return [lrange [live $seg] end-[expr {$n - 1}] end] }
        # ---- File > Open given up at the Load form ----
        fresh ; quiet ; set z0 [logsize]
        set rc [press {menu_pick File Open}]
        set seg [logslice $z0]
        check "R2192-L1 File > Open GIVEN UP AT THE LOAD FORM (the sheet as saved): nothing is loaded, and the log holds the comment of a door that did nothing and no live line (raised; the forms asked; level and sheet; live lines; the comment)" \
            [list $rc $::forms [at] [live $seg] [comments $seg {# declined: *}]] \
            [list 0 load {0 tb.sch} {} {{# declined: xschem load}}]
        fresh ; del RD ; quiet ; set z0 [logsize] ; set ::asksave no
        set rc [press {menu_pick File Open}]
        set seg [logslice $z0] ; set ::asksave {}
        check "R2192-L2 THE SAME WITH THE BENCH EDITED, `save file?` answered No, then the form given up: the sheet keeps its edit and its `*`, the comment and no live line (raised; `save file?` asked; the forms asked; the sheet; the deleted device is back; `*`; live lines; the comment)" \
            [list $rc $::saveasked $::forms [at] [has RD] [xschem get modified] [live $seg] [comments $seg {# declined: *}]] \
            [list 0 1 load {0 tb.sch} 0 1 {} {{# declined: xschem load}}]
        xschem set_modify 0
        fresh ; quiet ; set ::l_raised 0 ; set z0 [logsize]
        edit_logged ; set ::asksave yes
        set rc [press {menu_pick File Open}]
        set seg [logslice $z0] ; set ::asksave {}
        set sess [rbin $TB] ; set end0 [endstate2192]
        set got [list $rc $::l_raised $::saveasked $::forms [at] [xschem get modified] [expr {$sess ne $TB0}] [tail_of $seg 1] [comments $seg {# declined: *}]]
        check "R2192-L2b THE SAME, `save file?` answered Yes, then the form given up: the session wrote the bench's file, the log holds THE SAVE'S OWN LINE and then the comment of the open that did nothing, and that log given again writes the file too and ends there with no question (the session: raised; steps that raised; `save file?` asked; the forms asked; level and sheet; `*`; the file was written; the last live line; the comment. Then $AGAIN)" \
            [concat $got [again_on_fresh_copy $seg $end0 $sess]] [list 0 0 1 load {0 tb.sch} 0 1 {{xschem save}} {{# declined: xschem load}} 1 0 0 {} 0 0 1 1]
        fresh ; quiet ; set z0 [logsize]
        set rc [press {ciw_type {xschem load}}]
        set seg [logslice $z0]
        check "R2192-L3 `xschem load` TYPED in the Command window and given up at the Load form: the typed line is its comment, no live line (raised; the forms asked; live lines; comments that name the door)" \
            [list $rc $::forms [live $seg] [comments $seg {# declined: xschem load}]] \
            [list 0 load {} {{# declined: xschem load}}]
        fresh ; quiet ; set z0 [logsize] ; set wr0 [xschem get wires] ; set ::asksave no
        set rc [press {ciw_type {xschem wire 600 -300 700 -300 ; xschem load}}]
        set seg [logslice $z0] ; set ::asksave {}
        # turned by issue 2232's closing read (one rule for a door given up inside a typed line
        # of several commands): the row asserted the typed line whole and live with no comment,
        # and given again that line put the Load form up; now the wire's command is a line of
        # its own and the door given up is its comment
        check "R2192-L4 A TYPED LINE THAT DREW A WIRE AND THEN MET THE LOAD FORM GIVEN UP (`xschem wire ... ; xschem load`, `save file?` answered No) keeps its wire in the log, live, as a line of its own, and the door given up is its comment, never a live line (raised; the forms asked; wires made; the live lines; comments of a door that did nothing)" \
            [list $rc $::forms [expr {[xschem get wires] - $wr0}] [live $seg] [comments $seg {# declined: *}]] \
            [list 0 load 1 {{xschem wire 600 -300 700 -300}} {{# declined: xschem load}}]
        xschem set_modify 0
        # the same for a file of two lines given to `source` in the Command window
        set srcf [file join $scratch two_lines.tcl]
        wfile $srcf "xschem wire 600 -300 700 -300\nxschem load"
        fresh ; quiet ; set z0 [logsize] ; set wr0 [xschem get wires] ; set ::asksave no
        set rc [press [list ciw_type "source $srcf"]]
        set seg [logslice $z0] ; set ::asksave {}
        check "R2192-L4b THE SAME FOR `source <a file that draws a wire and then runs xschem load>` typed in the Command window: the typed line stays live, whole (raised; the forms asked; wires made; live lines that are the typed line; comments of a door that did nothing)" \
            [list $rc $::forms [expr {[xschem get wires] - $wr0}] [llength [lsearch -all -exact [live $seg] "source $srcf"]] [comments $seg {# declined: *}]] \
            [list 0 load 1 1 {}]
        xschem set_modify 0 ; file delete -force $srcf
        fresh ; quiet ; set z0 [logsize]
        set rc [press {xschem callback .drw 2 300 300 111 0 0 4}]
        set seg [logslice $z0]
        check "R2192-L5 (guard) THE KEY Ctrl-o given up at the Load form writes nothing, as before: no wrapper writes a key (raised; the forms asked; live lines; comments)" \
            [list $rc $::forms [live $seg] [comments $seg {# declined: *}]] \
            [list 0 load {} {}]

        # ---- File > Open selected schematic in new window, refused ----
        fresh ; quiet ; sel x1 ; set n0 [xschem get ntabs] ; set z0 [logsize] ; set ::house 1
        set rc [press {menu_pick File {Open selected schematic in new window}}]
        set seg [logslice $z0] ; set ::house 0
        check "R2192-L6 File > Open selected schematic in new window REFUSED AT A FULL HOUSE: no tab is made, the block stays selected, and the log holds the comment and no live line (raised; tabs made; the sentence said; what is selected; live lines; the comment)" \
            [list $rc [expr {[xschem get ntabs] - $n0}] [said {^Open in new window: could not open a new window or tab}] [lindex [xschem selected_set] 0] [live $seg] [comments $seg {# declined: *}]] \
            [list 0 0 1 x1 {} {{# declined: open_sub_schematic}}]
        # the same in a house that is full for real: tabs made by the editor's own command
        # until it takes no more (rows L6, L8 and L12 stand in for the count)
        fresh ; quiet ; set w0 [cur] ; set made 0
        for {set i 0} {$i < 60} {incr i} {
            set b [xschem get ntabs]
            catch {xschem new_schematic create {} {}} ; upd
            if {[xschem get ntabs] == $b} break
            incr made
        }
        to $w0 ; sel x1 ; quiet ; set nf [xschem get ntabs] ; set z0 [logsize]
        set full [hi_descend_house_full]
        set rc [press {menu_pick File {Open selected schematic in new window}}]
        set seg [logslice $z0]
        set got [list [expr {$made >= 2}] $full $rc [expr {[xschem get ntabs] - $nf}] [said {^Open in new window: could not open a new window or tab}] [lindex [xschem selected_set] 0] [live $seg] [comments $seg {# declined: *}]]
        tabs_gone $w0 ; xschem unselect_all
        check "R2192-L6b THE SAME IN A HOUSE THAT IS FULL FOR REAL (tabs made by the editor's own command until it takes no more): refused, the comment and no live line (tabs were made; the door's own count says full; raised; tabs made by the door; the sentence said; what is selected; live lines; the comment)" \
            $got [list 1 1 0 0 1 x1 {} {{# declined: open_sub_schematic}}]
        fresh ; quiet ; xschem select wire 0 ; set z0 [logsize]
        set rc [press {menu_pick File {Open selected schematic in new window}}]
        set seg [logslice $z0]
        check "R2192-L7 THE SAME DOOR WITH A SELECTION THAT HAS NO BLOCK (a wire): refused, the comment and no live line (raised; tabs made; the sentence said; live lines; the comment)" \
            [list $rc [expr {[xschem get ntabs] - $n0}] [said {^Open in new window: select an instance to descend into}] [live $seg] [comments $seg {# declined: *}]] \
            [list 0 0 1 {} {{# declined: open_sub_schematic}}]
        fresh ; quiet ; sel x1 ; set z0 [logsize] ; set ::house 1
        set rc [press {ciw_type open_sub_schematic}]
        set seg1 [logslice $z0]
        xschem unselect_all ; upd ; set z0 [logsize]
        set rc2 [press {ciw_type {open_sub_schematic x1}}]
        set seg2 [logslice $z0] ; set ::house 0
        check "R2192-L8 THE DOOR'S LINE TYPED in the Command window at a full house (bare, with the block selected; then by the block's name): the typed line is its comment, no live line (bare: raised, tabs made, live lines, comments that name the door; by name: the same)" \
            [list $rc [expr {[xschem get ntabs] - $n0}] [live $seg1] [comments $seg1 {# declined: open_sub_schematic*}] $rc2 [live $seg2] [comments $seg2 {# declined: open_sub_schematic*}]] \
            [list 0 0 {} {{# declined: open_sub_schematic}} 0 {} {{# declined: open_sub_schematic x1}}]
        xschem unselect_all

        # ---- File > Save as given up at its form ----
        fresh ; quiet ; set z0 [logsize]
        set rc [press {menu_pick File {Save as}}]
        set seg1 [logslice $z0] ; set f1 $::forms ; set z0 [logsize]
        set rc2 [press {menu_pick File {Save as symbol}}]
        set seg2 [logslice $z0]
        check "R2192-L9 File > Save as GIVEN UP AT ITS FORM: nothing is written, the comment and no live line; Save as symbol the same, with its own line (Save as: raised, the forms asked, live lines, the comment; Save as symbol: raised, the forms asked, live lines, the comment; files beside the bench)" \
            [list $rc $f1 [live $seg1] [comments $seg1 {# declined: *}] $rc2 $::forms [live $seg2] [comments $seg2 {# declined: *}] [beside]] \
            [list 0 saveas {} {{# declined: xschem saveas}} 0 saveas {} {{# declined: xschem saveas {} symbol}} {}]

        # ---- a second door into the properties, refused while the text's form is up ----
        set Q {xschem callback .drw 2 300 300 113 0 0 0}
        freshT ; quiet ; xschem select text 0 ; set z0 [logsize]
        set how [while_dialog $Q {set ::t2192 [wm title .dialog] ; menu_pick Properties Edit ; menu_pick Properties View ; menu_pick Properties {Edit with editor}}]
        foreach c [winfo children .] { if {[string match {.view*} $c]} { catch {destroy $c} } }
        upd
        set seg [logslice $z0]
        check "R2192-L10 THE TEXT'S FORM IS UP (the key q), then Properties > Edit, View and Edit with editor: each is refused, and each leaves the comment of a door that did nothing and no live line (the doors were pressed under the form; the form's title; the line said, times; live lines; the comments; `*`)" \
            [list $how $::t2192 [said {^Close the form that is open first$}] [live $seg] [comments $seg {# declined: *}] [xschem get modified]] \
            [list done {Enter text} 3 {} {{# declined: xschem edit_prop} {# declined: xschem view_prop} {# declined: xschem edit_vi_prop}} 0]
        freshT ; quiet ; xschem unselect_all ; set z0 [logsize] ; set ::t2192 {} ; set ::v2192 0
        set how [while_dialog $Q {set ::t2192 [wm title .dialog] ; menu_pick Properties View
            foreach c [winfo children .] { if {[string match {.view*} $c]} { incr ::v2192 ; catch {destroy $c} } }
            menu_pick Properties Edit}]
        foreach c [winfo children .] { if {[string match {.view*} $c]} { catch {destroy $c} } }
        upd
        set seg [logslice $z0]
        check "R2192-L11 UNDER ANOTHER FORM (the sheet's own property, q with nothing selected) THE RULE IS PER DOOR: Properties > View is not refused there and opens `View data`, and writes no line (the pick of a window to look at writes none: issue 2374); Properties > Edit is refused there and leaves its comment (the doors were pressed under the form; the form is not the text's; `View data` came; live lines; the comments)" \
            [list $how [expr {$::t2192 ne {Enter text} && $::t2192 ne {}}] $::v2192 [live $seg] [comments $seg {# declined: *}]] \
            [list done 1 1 {} {{# declined: xschem edit_prop}}]
        xschem unselect_all

        # ---- the road, replayed in a FRESH xschem ----
        freshT ; quiet ; set ::l_raised 0 ; set z0 [logsize]
        press {menu_pick File Open}
        L {xschem unselect_all} ; L "xschem select instance [idx x1]"
        set ::house 1 ; press {menu_pick File {Open selected schematic in new window}} ; set ::house 0
        L {xschem unselect_all}
        press {menu_pick File {Save as}}
        L {xschem select text 0}
        set how [while_dialog $Q {menu_pick Properties Edit}]
        L {xschem unselect_all} ; L "xschem select instance [idx RD]" ; L {xschem delete} ; L {xschem unselect_all}
        set seg [logslice $z0]
        set end0 [endstate2192]
        set fr [fresh_replay $seg $TBT]
        set frend {} ; catch {set frend [dict get $fr end]}
        check "R2192-L12 THE ROAD (File > Open given up at the Load form; the block selected and the door into a new tab refused at a full house; File > Save as given up; the text's form up and Properties > Edit refused; a device deleted) LEAVES FOUR COMMENTS AND ONLY THE LIVE LINES OF WHAT WAS DONE (steps that raised; the form was up; the comments; live lines of the four doors)" \
            [list $::l_raised $how [comments $seg {# declined: *}] [lsearch -all -inline -regexp [live $seg] {^(xschem load|open_sub_schematic|xschem saveas|xschem edit_prop)\M}]] \
            [list 0 done {{# declined: xschem load} {# declined: open_sub_schematic} {# declined: xschem saveas} {# declined: xschem edit_prop}} {}]
        set got {} ; catch {set got [list [dict get $fr answer] [dict get $fr raised] [dict get $fr stopped] [dict get $fr forms] [dict get $fr dialogs] [dict get $fr boxes] [expr {$frend eq $end0}]]}
        if {[lindex $got end] ne {1}} { puts "note: R2192-L13 session end {$end0} fresh replay {$fr}" }
        check "R2192-L13 THAT LOG REPLAYED IN A FRESH XSCHEM ends where the session ended: no form is asked, no tab is made, nothing stops (the replay's answer; raised; `replay STOPPED` lines; the forms asked; forms `.dialog` that came up; boxes; the end is the session's: tabs, the tab in front, each tab's level, sheet, devices, `*`, wires and texts)" \
            $got [list 1 0 0 {} 0 0 1]
        set fr [fresh_replay $seg $TBT 1]
        set frend {} ; catch {set frend [dict get $fr end]}
        set got {} ; catch {set got [list [dict get $fr answer] [dict get $fr raised] [dict get $fr stopped] [dict get $fr forms] [dict get $fr dialogs] [dict get $fr boxes] [expr {[dict get $frend sheets] eq [dict get $end0 sheets]}]]}
        if {[lindex $got end] ne {1}} { puts "note: R2192-L13b session end {$end0} fresh replay without a display {$fr}" }
        check "R2192-L13b THE SAME LOG REPLAYED IN A FRESH XSCHEM WITHOUT A DISPLAY ends on the session's sheets (the replay's answer; raised; `replay STOPPED` lines; the forms asked; forms that came up; boxes; each tab's level, sheet, devices, `*`, wires and texts are the session's)" \
            $got [list 1 0 0 {} 0 0 1]
        xschem set_modify 0

        # ---- `save file?` answered Yes: the save has its own line (row L2b above, rows Y) ----
        # Each road is driven with the bench's edit in the log, and the log is then given again
        # in a FRESH xschem on a FRESH COPY of the bench (the file as the fixture wrote it).

        fresh ; quiet ; set ::l_raised 0 ; set z0 [logsize]
        edit_logged ; set ::asksave yes ; set ::form_gives $TBT
        set rc [press {menu_pick File Open}]
        set seg [logslice $z0] ; set ::asksave {} ; set ::form_gives {}
        set sess [rbin $TB] ; set end0 [endstate2192]
        set got [list $rc $::l_raised $::saveasked $::forms [at] [xschem get modified] [expr {$sess ne $TB0}] [tail_of $seg 2] [comments $seg {# declined: *}]]
        check "R2192-Y2 THE SAME WITH A FILE CHOSEN at the Load form: the bench is saved and then the other sheet is loaded, and the log holds the save's line and then the load's with the file's name (the session: raised; steps that raised; `save file?` asked; the forms asked; level and sheet; `*`; the bench's file was written; the last two live lines; comments. Then $AGAIN)" \
            [concat $got [again_on_fresh_copy $seg $end0 $sess]] [list 0 0 1 load {0 tbt.sch} 0 1 [list {xschem save} "xschem load {$TBT}"] {} 1 0 0 {} 0 0 1 1]

        fresh ; quiet ; set ::l_raised 0 ; set z0 [logsize]
        edit_logged ; set ::asksave yes
        set rc [press {ciw_type {xschem load}}]
        set seg [logslice $z0] ; set ::asksave {}
        set sess [rbin $TB] ; set end0 [endstate2192]
        set got [list $rc $::l_raised $::saveasked $::forms [xschem get modified] [expr {$sess ne $TB0}] [tail_of $seg 1] [llength [lsearch -all -regexp [live $seg] {^xschem load\M}]]]
        check "R2192-Y3 `xschem load` TYPED on the edited bench, Yes, the form given up: the save's line is the line of that press (the Command window adds no line where the engine wrote one), no live line of the open (the session: raised; steps that raised; `save file?` asked; the forms asked; `*`; the file was written; the last live line; live lines of the open. Then $AGAIN)" \
            [concat $got [again_on_fresh_copy $seg $end0 $sess]] [list 0 0 1 load 0 1 {{xschem save}} 0 1 0 0 {} 0 0 1 1]

        # a typed line that did work first and ENDS in the door: since issue 2232 the commands
        # typed before the door are written first, live, and then the save's line (the row
        # asserted the typed line live and whole, with no line of the save: given again it asked
        # `save file?` again, and with a file chosen the save was in no line; the row that reads
        # the end of that log given again is R2232-Y2 of test_log_lines_replay_as_the_session_went_2232.tcl)
        fresh ; quiet ; set z0 [logsize] ; set wr0 [xschem get wires] ; set ::asksave yes
        set rc [press {ciw_type {xschem wire 600 -300 700 -300 ; xschem load}}]
        set seg [logslice $z0] ; set ::asksave {}
        set got [list $rc $::saveasked $::forms [expr {[xschem get wires] - $wr0}] [live $seg] [comments $seg {# declined: *}]]
        put_bench $TB0
        check "R2192-Y4 A TYPED LINE THAT DREW A WIRE AND THEN MET THE DOOR (`xschem wire ... ; xschem load`), Yes, the form given up: the wire's command is a live line of its own, the save's line follows it, and the door that did nothing leaves no live line (raised; `save file?` asked; the forms asked; wires made; live lines; comments)" \
            $got [list 0 1 load 1 {{xschem wire 600 -300 700 -300} {xschem save}} {{# declined: xschem load}}]

        # Yes where the save did not happen: a sheet that was never saved, its Save as form
        # given up (the door stops there); a read-only sheet with edits (its box answered OK:
        # nothing can be written, the door goes on to the Load form, which is given up)
        fresh ; quiet ; set ::l_raised 0 ; set z0 [logsize]
        L {xschem clear schematic} ; L {xschem wire 600 -300 700 -300} ; set ::asksave yes
        set rc [press {menu_pick File Open}]
        set seg [logslice $z0] ; set ::asksave {}
        set end0 [endstate2192]
        set got [list $rc $::l_raised $::saveasked $::forms [xschem get modified] [lsearch -all -inline -regexp [live $seg] {^xschem (save|saveas|load)\M}] [comments $seg {# declined: *}]]
        set ag1 [again_on_fresh_copy $seg $end0 $TB0]
        xschem set_modify 0
        fresh ; quiet ; set ::l_raised 0 ; set z0 [logsize] ; set b0 $::boxes
        edit_logged ; L {xschem set readonly 1} ; set ::asksave yes
        set rc [press {menu_pick File Open}]
        set seg [logslice $z0] ; set ::asksave {}
        set end0 [endstate2192]
        lappend got $rc $::l_raised $::saveasked [expr {$::boxes - $b0}] $::forms [xschem get modified] [lsearch -all -inline -regexp [live $seg] {^xschem (save|saveas|load)\M}] [comments $seg {# declined: *}]
        set ag2 [again_on_fresh_copy $seg $end0 $TB0]
        catch {xschem set readonly 0} ; xschem set_modify 0
        check "R2192-Y5 Yes WHERE THE SAVE DID NOT HAPPEN WRITES NO LINE OF A SAVE: a sheet never saved whose Save as form is given up (the door stops: no Load form), and a read-only bench with edits whose box is answered OK (the Load form comes and is given up); the log holds the door's comment alone and, given again, ends where the session ended, the edit unsaved (never saved: raised; steps that raised; `save file?` asked; the forms asked; `*`; live lines of a save or the open; the comment. Read-only: raised; steps that raised; `save file?` asked; boxes; the forms asked; `*`; live lines of a save or the open; the comment. Then, for each, $AGAIN -- here with its `*`, the bench's file untouched)" \
            [concat $got $ag1 $ag2] [list 0 0 1 saveas 1 {} {{# declined: xschem load}}  0 0 0 1 load 1 {} {{# declined: xschem load}}  1 0 0 {} 0 0 1 1  1 0 0 {} 0 0 1 1]

        # the comment at `Already open` answered Cancel, after a Yes: the same line cures it
        fresh ; quiet ; set ::l_raised 0 ; set w0 [cur] ; set z0 [logsize]
        L "xschem new_schematic create {} $TBT" ; L "xschem new_schematic switch $w0"
        edit_logged ; set a0 $::asked ; set ::asksave yes ; set ::form_gives $TBT ; set ::aoq cancel
        set rc [press {menu_pick File Open}]
        set seg [logslice $z0] ; set ::asksave {} ; set ::form_gives {} ; set ::aoq ok
        set sess [rbin $TB] ; set end0 [endstate2192]
        set got [list $rc $::l_raised $::saveasked $::forms [expr {$::asked - $a0}] [at] [xschem get modified] [expr {$sess ne $TB0}] [tail_of $seg 1] [comments $seg {# declined: *}]]
        set ag [again_on_fresh_copy $seg $end0 $sess]
        tabs_gone $w0
        check "R2192-Y6 THE FILE CHOSEN IS OPEN IN ANOTHER TAB AND `Already open` IS ANSWERED Cancel, after a Yes at `save file?`: the bench is saved and stays, and the log holds the save's line and then the comment (the session: raised; steps that raised; `save file?` asked; the forms asked; `Already open` asked; level and sheet; `*`; the file was written; the last live line; the comment. Then $AGAIN)" \
            [concat $got $ag] [list 0 0 1 load 1 {0 tb.sch} 0 1 {{xschem save}} {{# declined: xschem load}} 1 0 0 {} 0 0 1 1]

        # the key Ctrl-o comes to the same line: no wrapper writes a key, so the save's line
        # is the one line of that press
        fresh ; quiet ; set ::l_raised 0 ; set z0 [logsize]
        edit_logged ; set ::asksave yes
        set rc [press {xschem callback .drw 2 300 300 111 0 0 4}]
        set seg [logslice $z0] ; set ::asksave {}
        set sess [rbin $TB] ; set end0 [endstate2192]
        set got [list $rc $::l_raised $::saveasked $::forms [xschem get modified] [expr {$sess ne $TB0}] [tail_of $seg 1] [comments $seg {# declined: *}]]
        check "R2192-Y7 THE KEY Ctrl-o ON THE EDITED BENCH, Yes, the form given up: the save's line is written for the key too, and no comment (no wrapper writes a key) (the session: raised; steps that raised; `save file?` asked; the forms asked; `*`; the file was written; the last live line; comments. Then $AGAIN)" \
            [concat $got [again_on_fresh_copy $seg $end0 $sess]] [list 0 0 1 load 0 1 {{xschem save}} {} 1 0 0 {} 0 0 1 1]

        # a sheet never saved, Yes, a name given at the form `Save as`: the form logs its own
        # line, no bare `xschem save` is added (given again it would bring that form up)
        set NS [file join $scratch never2192.sch] ; file delete -force $NS
        fresh ; quiet ; set ::l_raised 0 ; set z0 [logsize]
        L {xschem clear schematic} ; L {xschem wire 600 -300 700 -300} ; set ::asksave yes ; set ::saveas_gives $NS
        set rc [press {menu_pick File Open}]
        set seg [logslice $z0] ; set ::asksave {} ; set ::saveas_gives {}
        set end0 [endstate2192] ; set wrote [file exists $NS]
        file delete -force $NS
        set got [list $rc $::l_raised $::saveasked $::forms [at] [xschem get modified] $wrote [lsearch -all -inline -regexp [live $seg] {^xschem (save|saveas|load)\M}] [comments $seg {# declined: *}]]
        set ag [again_on_fresh_copy $seg $end0 $TB0]
        lappend ag [file exists $NS]
        file delete -force $NS ; xschem set_modify 0
        check "R2192-Y8 A SHEET NEVER SAVED, Yes, A NAME GIVEN AT THE FORM `Save as`, then the Load form given up: the form's own line is the save's line, no bare `xschem save` beside it, then the comment (the session: raised; steps that raised; `save file?` asked; the forms asked; level and sheet; `*`; the file was written; live lines of a save or the open; the comment. Then $AGAIN -- the bench's file untouched; the named file is written again)" \
            [concat $got $ag] [list 0 0 1 {saveas load} {0 never2192.sch} 0 1 [list "xschem saveas {$NS} schematic"] {{# declined: xschem load}} 1 0 0 {} 0 0 1 1 1]

        # ---- the doors DONE keep their live line (rows D) ----
        set CP [file join $scratch copy2192.sch] ; file delete -force $CP
        fresh ; quiet ; set ::l_raised 0 ; set w0 [cur] ; set z0 [logsize]
        set ::saveas_gives $CP
        set rc1 [press {menu_pick File {Save as}}] ; set ::saveas_gives {}
        L {xschem unselect_all} ; L "xschem select instance [idx x1]"
        set rc2 [press {menu_pick File {Open selected schematic in new window}}]
        L "xschem new_schematic switch $w0" ; set ::form_gives $TBT
        set rc3 [press {menu_pick File Open}] ; set ::form_gives {}
        set seg [logslice $z0]
        set end0 [endstate2192] ; set wrote [file exists $CP]
        file delete -force $CP
        set got [list $rc1 $rc2 $rc3 $::l_raised $wrote [xschem get ntabs] [lsearch -all -inline -regexp [live $seg] {^(xschem saveas|open_sub_schematic|xschem load)\M}] [comments $seg {# declined: *}]]
        set ag [again_on_fresh_copy $seg $end0 $TB0]
        lappend ag [file exists $CP]
        tabs_gone $w0 ; file delete -force $CP
        check "R2192-D1 THREE DOORS DONE KEEP THEIR LIVE LINE: File > Save as with a name given, File > Open selected schematic in new window on the block, File > Open with a file chosen (the three presses raised; steps that raised; the copy was written; tabs beside the first; the doors' live lines, with the file's name; comments. Then $AGAIN -- the bench's file untouched; the copy is written again)" \
            [concat $got $ag] [list 0 0 0 0 1 1 [list "xschem saveas {$CP} schematic" {open_sub_schematic x1} "xschem load {$TBT}"] {} 1 0 0 {} 0 0 1 1 1]

        # ---- the REAL forms, left by Escape and by the close button of their window ----
        proc leave_form {w act} {
            if {$::lf_done} return
            if {[winfo exists $w] && [winfo viewable $w]} {
                set ::lf_done 1 ; lappend ::lf_how $act
                switch -- $act {
                    esc     { catch {event generate $w <KeyPress-Escape> ; event generate $w <KeyRelease-Escape>} ; after 2500 [list leave_form_still $w] }
                    wmclose { set s [wm protocol [winfo toplevel $w] WM_DELETE_WINDOW] ; if {$s ne {}} { catch {uplevel #0 $s} } else { catch {destroy [winfo toplevel $w]} } }
                }
                return
            }
            if {[clock milliseconds] - $::lf_t0 < 15000} { after 100 [list leave_form $w $act] } else { set ::lf_done 1 ; lappend ::lf_how never-came ; catch {destroy $w} }
        }
        proc leave_form_still {w} { if {[winfo exists $w]} { lappend ::lf_how still-up ; catch {destroy [winfo toplevel $w]} } }
        proc real_form {w act script} {
            set ::lf_done 0 ; set ::lf_t0 [clock milliseconds] ; set ::lf_how {} ; set ::real_forms 1
            after 100 [list leave_form $w $act]
            set rc [catch {uplevel #0 $script} r]
            set ::lf_done 1 ; set ::real_forms 0 ; upd
            if {$rc} { puts "note: real form {$script} raised: [string range $r 0 160]" }
            return [list $rc $::lf_how]
        }
        set got {}
        foreach {w act script} {
            .load     esc     {menu_pick File Open}
            .load     wmclose {menu_pick File Open}
            .saveform esc     {menu_pick File {Save as}}
            .saveform wmclose {menu_pick File {Save as}}
        } {
            fresh ; quiet ; set z0 [logsize]
            set how [real_form $w $act $script]
            set seg [logslice $z0]
            lappend got [list $how [at] [live $seg] [comments $seg {# declined: *}]]
        }
        check "R2192-D2 THE REAL FORMS, LEFT BY Escape AND BY THE CLOSE BUTTON OF THEIR WINDOW: the Load form of File > Open and the form of File > Save as, each way, leave the comment and no live line (for each of the four: raised and how the form was left; level and sheet; live lines; the comment)" \
            $got [list [list {0 esc} {0 tb.sch} {} {{# declined: xschem load}}] [list {0 wmclose} {0 tb.sch} {} {{# declined: xschem load}}] \
                       [list {0 esc} {0 tb.sch} {} {{# declined: xschem saveas}}] [list {0 wmclose} {0 tb.sch} {} {{# declined: xschem saveas}}]]

        # ---- the door typed in another spelling ----
        set got {}
        foreach line {{::xschem load} {xschem  load} {xschem saveas ;# a look} {xschem load;}} {
            fresh ; quiet ; set z0 [logsize]
            set rc [press [list ciw_type $line]]
            set seg [logslice $z0]
            lappend got [list $rc $::forms [live $seg] [comments $seg {# declined: *}]]
        }
        check "R2192-D3 THE DOOR TYPED IN ANOTHER SPELLING (`::xschem load`; two blanks; a comment behind `xschem saveas`; a `;` behind it) and given up at its form: the typed line is its comment as it was typed, no live line (for each: raised; the forms asked; live lines; the comment)" \
            $got [list [list 0 load {} {{# declined: ::xschem load}}] [list 0 load {} {{# declined: xschem  load}}] \
                       [list 0 saveas {} {{# declined: xschem saveas ;# a look}}] [list 0 load {} {{# declined: xschem load;}}]]
        xschem set_modify 0
    }
}

catch {rename ::hi_descend_house_full {} ; rename ::hi_descend_house_full_r2192 ::hi_descend_house_full}
if {$GUI && !$tabs0} { set ::tabbed_interface 0 ; catch {setup_tabbed_interface} ; update }
file delete -force $TBT
finish
