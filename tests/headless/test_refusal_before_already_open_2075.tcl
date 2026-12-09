# test_refusal_before_already_open_2075.tcl -- issue 2075 (doc/claude/issues/2075-*.md; the
# card `already-open-is-asked-at-doors-that-are-then-refused`, answered `first`).
#
# Before: at some doors into a new tab the box `Already open` came first, was answered, and
# the door was then refused. Two families. (A) The bench edited and its autosave file not
# writable: the Descend form's New tab and File > Open selected schematic in new window asked,
# made a tab, said the autosave sentence for the write that tab tried, took the tab down and
# refused; the File menu's entry left a `0` in the Command window. (B) Every place for a
# window or tab taken: where another tab shows the sheet asked for, the box and then the
# refusal. Now the refusal comes before the box (newwin_refused_first, src/xschem.tcl;
# door_unwritable_check(), src/save.c; create_new_tab(), create_new_window(), src/xinit.c; the
# `load` and `load_new_window` arms of the dispatcher; ask_new_file(), src/actions.c).
#
#   T2075-A*  the autosave file read-only: both doors refused before anything is asked, made
#             or said for a tab; another session's file refused before the box too
#   T2075-B*  the full house: the doors that go to the tab that shows the sheet (no box), and
#             the doors that say the sentence (no box)
#   T2075-G*  what must stay: the box with a place free and a file that can be written
#   T2075-R*  a read-only library (the bench's own file read-only too): the door opens, as it
#             always did; the refusal comes first only where the tab was refused after the box
#
# Seen red on the code before the cure: doc/claude/left_1915_batch/receipts/R10-T-fix.md.
source [file join [file dirname [info script]] scratch.tcl]
set suite_name refusal_first_2075
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]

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
if {[llength [info commands ::ciw_echo]]} { rename ::ciw_echo ::ciw_echo_2075 }
proc ::ciw_echo {line {tag {}}} { lappend ::said $line ; return }
proc said {pat} { return [llength [lsearch -all -regexp $::said $pat]] }
# every box that asks is counted; `Already open` is answered with ::aoq
set ::asked 0 ; set ::aoq ok ; set ::boxes 0
if {[llength [info commands ::already_open_question]]} { rename ::already_open_question ::already_open_question_2075 }
proc ::already_open_question {args} { incr ::asked ; return $::aoq }
foreach b {alert_ tk_messageBox} {
    if {[info commands $b] ne {}} {
        rename $b ${b}_2075
        proc $b {args} { incr ::boxes ; return ok }
    }
}
# a tab that a door makes takes the bench's edits from the autosave file: counted
set ::restored 0
rename newwin_restore_unsaved newwin_restore_unsaved_2075
proc newwin_restore_unsaved {src} { incr ::restored ; newwin_restore_unsaved_2075 $src }
set ::BG {}
if {$GUI} { proc ::bgerror {msg} { lappend ::BG $msg ; puts "note: a background error: [string range $msg 0 200]" } }
proc quiet {} {
    catch {xschem statusmsg { }}
    set ::said {} ; set ::asked 0 ; set ::boxes 0 ; set ::restored 0 ; set ::autosave_failed_said {}
    set ::descend_refused_msg {} ; set ::descend_refused_brief {}
}
proc sline {} {
    set t {}
    if {$::GUI} { catch {set t [[xschem get top_path].statusbar.1 cget -text]} } \
    else { catch {set t [xschem get statusmsg]} }
    return [string trim $t]
}
# the bench as a refusal must leave it: level and sheet, devices, `*`, what is selected, the
# count of tabs, and the autosave file's bytes and time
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
set BOX [expr {$GUI ? 1 : 0}]   ;# `Already open` is a box: it is asked with a display only

set tabs0 0 ; catch {set tabs0 $::tabbed_interface}
set ::tabbed_interface 1
if {$GUI} { catch {setup_tabbed_interface} ; update }

group A {
    set BRIEF {Not going down: File > Save first (autosave file not writable).}
    set REST { not going down\. 'tb\.sch' has unsaved edits and its autosave file cannot be written \(.*tb~\.sch\): File > Save first}
    set AUTOS {the autosave file of this edit could not be written}
    # the first words of the refusal name the door the hand used
    foreach {row row2 door name WORD} {
        A1 A2 form {the Descend form's New tab} {Descend:}
        A3 A4 menu {File > Open selected schematic in new window} {Open in new window:}
    } {
        set WHOLE "^$WORD$REST"
        fresh
        del RD
        file attributes $TBB -permissions 0444
        if {[file writable $TBB]} {
            puts "skip: T2075-$row T2075-$row2 the autosave file is writable although read-only (a privileged user)"
            catch {file attributes $TBB -permissions 0644}
            xschem set_modify 0
            continue
        }
        sel x1
        quiet ; set s0 [stands]
        if {$door eq {form}} {
            set r [by_hand {hi_descend_newwin x1 [list schematic schematic $BLK] tab 1 edit}]
        } else {
            set r [by_hand {open_sub_schematic}]
        }
        upd
        if {$row eq {A1}} { puts "note: the refusal as the product says it: $::descend_refused_msg" }
        check "T2075-$row THE BENCH EDITED, ITS AUTOSAVE FILE READ-ONLY, $name: REFUSED BEFORE ANYTHING IS ASKED OR MADE (the answer; `Already open` asked; other boxes; a tab was given the bench's edits; the autosave sentence said for such a tab: in the variable, in the Command window; the refusal begins `$WORD`, names the file and File > Save first; the status line)" \
            [list $r $::asked $::boxes $::restored [expr {$::autosave_failed_said ne {}}] [said $AUTOS] \
                  [regexp $WHOLE $::descend_refused_msg] [sline]] \
            [list 0 0 0 0 0 0 1 $BRIEF]
        check "T2075-$row2 ...AND THE BENCH IS AS IT WAS: the tab in front, level and sheet, devices, `*`, the block selected, the count of tabs, the autosave file's bytes and time, nothing new beside the cell; on a display the Command window got the refusal once" \
            [list [expr {[stands] eq $s0}] [lindex [lindex $s0 4] 0] [expr {$GUI ? [said "^$WORD not going down\\."] : 1}]] \
            {1 x1 1}
        catch {file attributes $TBB -permissions 0644}
        xschem set_modify 0
    }

    # the Descend form's door into the symbol view: its own first words
    fresh
    del RD
    file attributes $TBB -permissions 0444
    if {[file writable $TBB]} {
        puts "skip: T2075-A8 the autosave file is writable although read-only (a privileged user)"
    } else {
        sel x1
        quiet ; set s0 [stands]
        set r [by_hand {hi_descend_newwin x1 [list symbol symbol [file join $scratch blk.sym]] tab 1 edit}]
        upd
        check "T2075-A8 THE DESCEND FORM'S DOOR INTO THE SYMBOL VIEW, THE AUTOSAVE FILE READ-ONLY: refused before the box, and the sentence begins `Descend symbol:` (the answer; `Already open` asked; a tab given the edits; the first words; the status line; everything as it was)" \
            [list $r $::asked $::restored [regexp "^Descend symbol:$REST" $::descend_refused_msg] [sline] [expr {[stands] eq $s0}]] \
            [list 0 0 0 1 $BRIEF 1]
    }
    catch {file attributes $TBB -permissions 0644}
    xschem set_modify 0

    # the File menu's own command: the answer of the door is not left in the Command window
    fresh
    del RD
    file attributes $TBB -permissions 0444
    if {[file writable $TBB]} {
        puts "skip: T2075-A5 the autosave file is writable although read-only (a privileged user)"
    } else {
        sel x1
        quiet
        set rc [catch {menu_action_logged open_sub_schematic} e]
        upd
        check "T2075-A5 THE FILE MENU'S ENTRY (its own command) AT THAT DOOR: no `0` is left in the Command window, no autosave sentence, no box (raised; a line that is `0` or `1`; the autosave sentence; `Already open` asked; a tab given the edits; the status line)" \
            [list $rc [said {^[01]$}] [said $AUTOS] $::asked $::restored [sline]] \
            [list 0 0 0 0 0 $BRIEF]
    }
    catch {file attributes $TBB -permissions 0644}
    xschem set_modify 0

    # another xschem session's file beside the bench: refused before the box, the block still selected
    # A7 TURNED AT THE JOIN WITH ISSUE 2040: the Descend form's door begins this refusal with
    # `Descend:` too (newwin_foreign_refusal takes the door's word from newwin_refused_first);
    # it began `Open in new window:` at both doors, the literal of issue 2040.
    foreach {row door WORD} {A6 menu {Open in new window:} A7 form {Descend:}} {
        fresh
        set ::autosave_backup 0
        xschem wire 2000 2000 2100 2000
        set ::autosave_backup 1
        wfile $TBB "$head\nC {devices/res} 900 900 0 0 {name=ROTHER value=1}"
        sel x1
        quiet ; set s0 [stands]
        if {$door eq {form}} {
            set r [by_hand {hi_descend_newwin x1 [list schematic schematic $BLK] tab 1 edit}]
        } else {
            set r [by_hand {open_sub_schematic}]
        }
        upd
        check "T2075-$row ANOTHER XSCHEM SESSION'S AUTOSAVE FILE BESIDE THE EDITED BENCH, THE DOOR ($door): refused before the box, in the words about the other session, which begin with the door's own word, and everything is as it was, the block still selected (the answer; `Already open` asked; a tab given the edits; the sentence; everything as it was; selected)" \
            [list $r $::asked $::restored [said "^$WORD not going down\\..*another xschem session"] \
                  [expr {[stands] eq $s0}] [lindex [xschem selected_set] 0]] \
            {0 0 0 1 1 x1}
        file delete -force $TBB
        xschem set_modify 0
    }
}

group G {
    # the file can be written: the box is asked as before; Cancel opens nothing and writes nothing
    fresh
    del RD
    sel x1
    if {!$GUI} {
        puts "skip: T2075-G1 the box `Already open` is asked only with a display"
    } else {
        quiet ; set s0 [stands] ; set ::aoq cancel
        set r [by_hand {open_sub_schematic}] ; upd
        check "T2075-G1 THE AUTOSAVE FILE CAN BE WRITTEN: `Already open` is asked as before, and Cancel opens nothing and writes nothing (the answer; asked; a tab given the edits; everything as it was, the autosave file's bytes and time too)" \
            [list $r $::asked $::restored [expr {[stands] eq $s0}]] {0 1 0 1}
    }
    quiet ; set ::aoq ok
    set w0 [cur]
    set r [by_hand {open_sub_schematic}] ; upd
    check "T2075-G2 ...AND OK OPENS THE BLOCK IN A NEW TAB, as before (the answer; asked; a tab given the edits; in front: a new tab, one level down, on the block; nothing said)" \
        [list $r $::asked $::restored [expr {[cur] ne $w0}] [at] [said {not going down}]] \
        [list 1 $BOX 1 1 {1 blk.sch} 0]
    tabs_gone $w0
    xschem set_modify 0

    # a read-only library: the cell file read-only too (RO1), or the whole folder with it (RO2).
    # The tab the door makes shows the bench read-only and takes no edit: the door opens, as before
    foreach {row state door name} {
        R1 RO1 menu {File > Open selected schematic in new window}
        R2 RO1 form {the Descend form's New tab}
        R3 RO2 menu {File > Open selected schematic in new window}
        R4 RO2 form {the Descend form's New tab}
    } {
        fresh
        del RD
        set w0 [cur]
        file attributes $TBB -permissions 0444
        file attributes $TB -permissions 0444
        if {$state eq {RO2}} { file attributes $scratch -permissions 0555 }
        if {[file writable $TBB] || [file writable $TB]} {
            puts "skip: T2075-$row a read-only file can be written here (a privileged user)"
        } else {
            set a0 [rbin $TBB]
            sel x1
            quiet ; set ::aoq ok
            if {$door eq {form}} {
                set r [by_hand {hi_descend_newwin x1 [list schematic schematic $BLK] tab 1 edit}]
            } else {
                set r [by_hand {open_sub_schematic}]
            }
            upd
            set new [list [expr {[cur] ne $w0}] [at]]
            set told [list [said {not going down}] [regexp {not going down} [sline]]]
            catch {xschem new_schematic switch $w0} ; upd
            check "T2075-$row THE BENCH'S OWN FILE READ-ONLY TOO ($state: [expr {$state eq {RO1} ? {the cell file and the autosave file} : {the folder, the cell file and the autosave file}}]), $name: THE DOOR OPENS, AS IT ALWAYS DID: `Already open` is asked on a display, the block opens in a new tab, nothing is refused, and the first tab keeps its edit, its `*` and its autosave file (the answer; asked; {a new tab, level and sheet}; {a refusal said, in the status line}; the first tab: level and sheet, `*`, RD on the sheet; the autosave file's bytes as they were)" \
                [list $r $::asked $new $told [at] [xschem get modified] [has RD] [expr {[rbin $TBB] eq $a0}]] \
                [list 1 $BOX {1 {1 blk.sch}} {0 0} {0 tb.sch} 1 0 1]
        }
        catch {file attributes $scratch -permissions 0755}
        catch {file attributes $TB -permissions 0644}
        catch {file attributes $TBB -permissions 0644}
        tabs_gone $w0
        xschem set_modify 0
    }

    # a device that is no block, the autosave file read-only: the device's own refusal, as before
    fresh
    del RD
    file attributes $TBB -permissions 0444
    if {[file writable $TBB]} {
        puts "skip: T2075-G3 the autosave file is writable although read-only (a privileged user)"
    } else {
        sel V1
        quiet ; set w0 [llength [xschem windows]]
        set r [by_hand {open_sub_schematic}] ; upd
        check "T2075-G3 A DEVICE THAT IS NO BLOCK AT THAT DOOR, THE AUTOSAVE FILE READ-ONLY: refused for the device, as before, and no box (the answer; `Already open` asked; the sentence about the device; no tab left)" \
            [list $r $::asked [said {is not a block}] [expr {[llength [xschem windows]] - $w0}]] {0 0 1 0}
    }
    catch {file attributes $TBB -permissions 0644}
    xschem set_modify 0
}

set S_CIW {^New window or tab: could not open one, every place is taken \(close a window or tab first\)$}
group B {
    fresh
    set w0 [cur]
    # the house is filled by the editor's own command until it takes no more
    set made {}
    for {set i 0} {$i < 60} {incr i} {
        set b [xschem get ntabs]
        catch {xschem new_schematic create {} {}} ; upd
        if {[xschem get ntabs] == $b} break
        lappend made [xschem get last_created_window]
    }
    set full [xschem get ntabs]
    set last [lindex $made end] ; set ta [lindex $made 1] ; set tb [lindex $made 2]
    to $last ; xschem load $OTH ; xschem unselect_all
    to $ta ; xschem load [file join $scratch blk.sym] ; xschem unselect_all
    to $tb ; xschem load $BLK ; xschem unselect_all
    to $w0
    del RD
    check "T2075-B0 THE HOUSE IS FULL (places made beside the first; the editor's count says full)" \
        [list [expr {[llength $made] >= 3}] [hi_descend_house_full]] {1 1}

    # where another tab shows the sheet asked for: the door goes there, with no box
    quiet ; set ::aoq ok
    set rc [catch {by_hand {xschem new_schematic create {} $OTH}} r] ; upd
    check "T2075-B1 `xschem new_schematic create {} <sheet>`, THE SHEET SHOWN BY ANOTHER TAB, THE HOUSE FULL: the door goes to that tab and no box is asked (raised; `Already open` asked; in front: the tab that shows it; the refusal said; places as they were)" \
        [list $rc $::asked [expr {[cur] eq $last}] [said $S_CIW] [expr {[xschem get ntabs] == $full}]] {0 0 1 0 1}
    to $tb ; xschem unselect_all
    quiet
    set rc [catch {by_hand {xschem symbol_in_new_window}} r] ; upd
    check "T2075-B2 `xschem symbol_in_new_window`, NOTHING SELECTED, THE SYMBOL SHOWN BY ANOTHER TAB: goes to that tab, no box ({raised, answer}; asked; in front: the symbol's tab; the refusal said)" \
        [list [list $rc $r] $::asked [expr {[cur] eq $ta}] [said $S_CIW]] {{0 1} 0 1 0}
    to $ta ; xschem unselect_all
    quiet
    set rc [catch {by_hand {open_sub_schematic}} r] ; upd
    check "T2075-B3 File > `Open selected schematic in new window` PRESSED IN A SYMBOL'S TAB, ITS SCHEMATIC SHOWN BY ANOTHER TAB: goes to that tab, no box ({raised, answer}; asked; in front: the schematic's tab; a refusal said)" \
        [list [list $rc $r] $::asked [expr {[cur] eq $tb}] [said {could not open}]] {{0 1} 0 1 0}

    # where only the tab in front shows the sheet: the sentence, no box, nothing else
    to $w0 ; xschem unselect_all
    quiet ; set s0 [stands]
    set rc [catch {by_hand {xschem new_schematic create {} $TB}} r] ; upd
    check "T2075-B4 `xschem new_schematic create {} <the sheet in front>`, NO OTHER TAB SHOWS IT, THE HOUSE FULL: the sentence, and no box (raised; asked; the sentence in the Command window; everything as it was)" \
        [list $rc $::asked [said $S_CIW] [expr {[stands] eq $s0}]] {0 0 1 1}

    if {!$GUI} {
        puts "skip: T2075-B5 T2075-B6 T2075-B7 an open is routed to a new tab, and the file dialog is put up, only with a display"
    } else {
        # a recent-file entry's command, the sheet shown by another tab
        quiet ; set s0 [stands] ; set ro0 [xschem get readonly]
        set rc [catch {by_hand {xschem load -gui -readonly $OTH}} r] ; update
        check "T2075-B5 A RECENT-FILE ENTRY (its command) FOR A SHEET ANOTHER TAB SHOWS, THE HOUSE FULL: the sentence before `Already open`, which is not asked (raised; asked; the sentence; everything as it was; the tab in front not made read-only)" \
            [list $rc $::asked [said $S_CIW] [expr {[stands] eq $s0}] [expr {[xschem get readonly] == $ro0}]] {0 0 1 1 1}
        # File > Open with `open_in_new_window` on: its command, the file dialog answered with the sheet
        set oinw 0 ; catch {set oinw $::open_in_new_window}
        set ::open_in_new_window 1
        set nfb 0 ; catch {set nfb $::new_file_browser}
        set ::new_file_browser 0
        if {[llength [info commands ::load_file_dialog]]} { rename ::load_file_dialog ::load_file_dialog_2075 }
        proc ::load_file_dialog {args} { return $::OTH }
        if {[llength [info commands ::load_additional_files]]} { rename ::load_additional_files ::load_additional_files_2075 }
        proc ::load_additional_files {args} { return }
        quiet ; set s0 [stands]
        set rc [catch {by_hand {xschem load}} r] ; update
        check "T2075-B6 File > `Open` WITH `open_in_new_window` ON, A SHEET ANOTHER TAB SHOWS PICKED, THE HOUSE FULL: the sentence, and `Already open` is not asked (raised; asked; the sentence; everything as it was)" \
            [list $rc $::asked [said $S_CIW] [expr {[stands] eq $s0}]] {0 0 1 1}
        rename ::load_file_dialog {}
        if {[llength [info commands ::load_file_dialog_2075]]} { rename ::load_file_dialog_2075 ::load_file_dialog }
        rename ::load_additional_files {}
        if {[llength [info commands ::load_additional_files_2075]]} { rename ::load_additional_files_2075 ::load_additional_files }
        set ::open_in_new_window $oinw
        set ::new_file_browser $nfb
        # the command the other doors into a new tab run with a name
        quiet ; set s0 [stands]
        set rc [catch {by_hand {xschem load_new_window $OTH}} r] ; update
        check "T2075-B7 `xschem load_new_window <sheet>` (the file chooser's and the Library Manager's door), THE SHEET SHOWN BY ANOTHER TAB, THE HOUSE FULL: the sentence, no box (raised; asked; the sentence; everything as it was)" \
            [list $rc $::asked [said $S_CIW] [expr {[stands] eq $s0}]] {0 0 1 1}
    }

    # one place free: the box is asked as before, and Cancel goes to the tab that shows the sheet
    set victim [lindex $made 0]
    to $victim
    catch {xschem set_modify 0}
    catch {xschem new_schematic destroy $victim {}} ; upd
    to $w0
    quiet ; set ::aoq cancel
    set rc [catch {by_hand {xschem new_schematic create {} $OTH}} r] ; upd
    check "T2075-G4 WITH ONE PLACE FREE THE BOX IS ASKED AS BEFORE, AND Cancel GOES TO THE TAB THAT SHOWS THE SHEET (raised; asked; in front: that tab; the refusal said)" \
        [list $rc $::asked [expr {[cur] eq $last}] [said $S_CIW]] [list 0 $BOX 1 0]
    set ::aoq ok
    to $w0
    xschem set_modify 0
    tabs_gone $w0
    if {$GUI} { check "T2075-B9 NOTHING RAISED IN THE BACKGROUND" $::BG {} }
}

# ── J: THE JOIN WITH ISSUE 2078 ── A FORM WAITS IN THE WINDOW IN FRONT: THE DOOR REFUSES FIRST.
# newwin_refused_first (src/xschem.tcl) asks alt2::other_mark (src/alt2_toggle_view.tcl: the
# window carries a mark that is not the key's own) before every other test of the door. The
# form that waits is the one of Tools > Insert text (its own command, `xschem place_text`,
# which marks the window while its dialog is up); the doors are pressed by their own commands
# while it waits (the File menu's entry; the Descend form's New tab; the command the user's
# Ctrl-Shift-x runs, the Descend form's New window). Seen red on the code before the join:
# doc/claude/left_1915_batch/receipts/R10-JOIN-JT.md.
group J {
    if {!$GUI} {
        puts "skip: T2075-J1 T2075-J2 T2075-J3 a form that waits needs a display"
    } else {
        proc jd_poll {} {
            if {$::jd_did ne {}} { return }
            if {[winfo exists .dialog]} {
                set ::jd_did BUSY
                set ::jd_sem [expr {[xschem get semaphore] > 0}]
                sel x1
                quiet
                set ::jd_other -1 ; catch {set ::jd_other [alt2::other_mark]}
                if {[catch {uplevel #0 $::jd_door} e]} { set ::jd_did "RAISED:$e" } else { set ::jd_did done }
                catch {update}
                set ::jd_seen [list $::asked $::boxes $::restored [said {^Close the dialog of the command under way first}] \
                                   [said "nothing was opened \\($::jd_verb\\)\$"] [sline]]
                catch {destroy .dialog}
                return
            }
            if {[clock milliseconds] - $::jd_t0 < 20000} { after 30 jd_poll } else { set ::jd_did TIMEOUT }
        }
        foreach {row door name VERB} {
            J1 {menu_action_logged open_sub_schematic} {File > Open selected schematic in new window (the File menu's own command)} {Open in new window}
            J2 {hi_descend_newwin x1 [list schematic schematic $::BLK] tab 1 edit} {the Descend form's New tab} {Descend}
            J3 {hi_descend target=new_window mode=readonly} {the Descend form's New window, as the user's Ctrl-Shift-x runs it} {}
        } {
            fresh
            del RD
            set w0 [cur]
            set n0 [llength [xschem windows]]
            set b0 [bak]
            set sem0 [xschem get semaphore]
            set ::jd_did {} ; set ::jd_t0 [clock milliseconds] ; set ::jd_door $door ; set ::jd_verb $VERB
            set ::jd_seen {} ; set ::jd_sem {} ; set ::jd_other {}
            after 30 jd_poll
            catch {xschem place_text}        ;# Tools > Insert text: its dialog waits, the door is pressed, the dialog is closed
            upd
            if {$::jd_did eq {}} { set ::jd_did NOFORM }
            set after [list [expr {[llength [xschem windows]] - $n0}] [expr {[cur] eq $w0}] [at] [xschem get modified] \
                            [expr {[bak] eq $b0}] [expr {[xschem get semaphore] == $sem0}]]
            if {$VERB ne {}} {
                check "T2075-$row A FORM WAITS IN THE WINDOW IN FRONT (Tools > Insert text; the window is marked busy), $name: THE DOOR REFUSES FIRST with one sentence, the one Alt-2 says there, and nothing else: `Already open` is not asked, no box, no tab is made or given the edits, nothing is written ({the door ran; the window marked while the form waited; alt2::other_mark there}; {`Already open` asked; boxes; a tab given the edits; the sentence in the Command window; it names the door; the status line}; {tabs made; in front; level and sheet; `*`; the autosave file's bytes and time; the window's mark afterwards})" \
                    [list [list $::jd_did $::jd_sem $::jd_other] $::jd_seen $after] \
                    [list {done 1 1} [list 0 0 0 1 1 "Close the dialog of the command under way first, or let it end ($VERB)"] \
                          {0 1 {0 tb.sch} 1 1 1}]
            } else {
                # the command of the form (`hi_descend ...`) has a guard of its own, older than both
                # issues, which stops it before the door while the window is busy: what must hold
                # there is that nothing is asked, made or written (what it SAYS there is an open
                # card of the join's receipt, so this row does not look at the words)
                check "T2075-$row A FORM WAITS IN THE WINDOW IN FRONT, $name: nothing is asked, made or written ({the command ran; the window marked while the form waited}; {`Already open` asked; boxes; a tab given the edits}; {tabs made; in front; level and sheet; `*`; the autosave file's bytes and time; the window's mark afterwards})" \
                    [list [list $::jd_did $::jd_sem] [lrange $::jd_seen 0 2] $after] \
                    [list {done 1} {0 0 0} {0 1 {0 tb.sch} 1 1 1}]
            }
            catch {destroy .dialog}
            tabs_gone $w0
            xschem set_modify 0
        }
        check "T2075-J9 NOTHING RAISED IN THE BACKGROUND" $::BG {}
    }
}

set ::tabbed_interface $tabs0
if {$GUI} { catch {setup_tabbed_interface} ; update }
finish
