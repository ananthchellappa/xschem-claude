# test_put_down_selects_2303.tcl -- issue 2303: a thing put down replays with the session's
# selection (doc/claude/issues/2303-*.md).
#
# Click V1, press `t`, put the text down, press Delete: the session deletes the text and keeps
# V1. The session log given again deleted V1 and kept the text: the put-down's line made the
# thing and touched no selection, and a placement begun by its key lets the selection go with
# no line. Now the put-down's own line ends with the word `selected`: given again it lets the
# selection go and selects what it made, as the paste's line always did.
#
#   S*  every arm: the three commands given by hand with the word (`xschem instance`, `xschem
#       text`, `xschem add_symbol_pin` with coordinates): what was selected is let go, the thing
#       made is the selection, the Delete key then takes the thing made; without the word, with
#       a number in the word's place and with another word each does what it did; with a thing
#       in hand the thing is made and the hand is left alone; a symbol that is refused lets
#       nothing go
#   F*  every arm: lines written by hand, given to a FRESH xschem by the replay door's own
#       runner (a symbol, a text, a symbol pin): with the word the replay ends with the thing
#       selected; lines of before the word end as they did, with the selection of before
#   W*  the session's own lines (they need the session log: run_suites.sh --logdir, and the
#       display lane of the full regression): a text by `t`, a symbol by Shift-I, a net label
#       by its key, a text, a symbol and a schematic pin by a typed command, a symbol pin; with
#       V1 selected before and with nothing selected; in the user's settings (the Cadence
#       keys) and with the stock keys and mouse. The put-down's line ends with the word
#       and the log has no line more than before; the lines given again here and in a fresh
#       xschem end as the session did; so do `m` and a click, the Delete key, `u`, `u`, `U`
#       after them. A net label put down ON a wire (which is cut there) the same.
#
#   L*  the one line of a start that let the selection go and ended in no put-down, `xschem
#       unselect_all 1 start`: given by hand it lets the whole selection go with no step and no
#       `*`, and does nothing with a copy in hand (every arm); given to a fresh xschem (every
#       arm); with the session log: it is written to the log's file alone and not shown in the
#       Command window, late (before the next line of the log, and when xschem ends); a start
#       that has a line of its own (typed in the Command window) gets none; a put-down gets none;
#       a door that began and never asked does not make the next key's start its own (L12)
#   G*  (the session log) the roads on which a session lets the selection go with no put-down
#       after it, each by keys and presses in the user's settings, with `persistent_command` on
#       and off, its lines given again in a fresh xschem, then the Delete key in both: the end
#       and what the Delete key takes are the session's. The instance form of the key `i` and
#       the Add Pin form (they take the next thing in hand after every put-down), given up by
#       Escape, the form's Close, its window destroyed, `u`, the Delete key, another tool's key,
#       a field changed; a text, a symbol and a net label by their keys, given up, their form
#       or dialog cancelled, and after a put-down each next gesture; a paste given up; a click
#       right after a start that was given up (the start's line stands before the click's).
#       The form Add Wire Label of the plain key `l` (a name typed and the label given up, put
#       down on a wire, the form closed with no name) and the toolbar's Insert Text button
#       (the form cancelled, the text given up, the text put down). Tools > `Insert text`
#       with the pointer moved over the sheet while its form waits: the start's line AND the
#       entry's own line are in the file, and given again they end as the session. The
#       fresh xschem of a form's road has a display (the forms open there). The right
#       button's menu (`Insert text`, `Insert symbol`, `Paste`: a pick writes no line), the
#       Insert key, and the two `-place` commands given bare, each given up and put down.
#   X*  (the session log, a display) a second tab and a second window: a put-down there leaves
#       the other's selection alone, and a start given up in one tab has its line before the
#       line that makes the next tab; `u` right after a replayed put-down with V1 clicked first.
#       Two SEPARATE schematic windows (a tab taken out by `Detach to window`; the pointer's
#       crossing writes no line, so a log cannot say in which of the two a replay reads the
#       line): while a second one is open NO line of a start is written, before a line and at
#       xschem's end (X5 to X10 and X14); once it is closed the line is written again (the
#       controls X11 and X12). A Waveforms window is no schematic window: beside one sheet it
#       turns nothing off (X12), and a line written from it brings the sheet's mark out (X13)
#   R*  every arm: `xschem escape_armed_tool` by hand gives up a wire tool that waits and
#       keeps the selection, and leaves a paste on the pointer; `xschem in_hand_or_begun`
#       by hand answers 1 with a paste on the pointer and changes nothing (R-cmd-*). And
#       (a display with the menu bar) Tools > `Replay action log...` picked in an xschem
#       where a tool only waits for a click, and the door typed in the Command window: the
#       tool is given up before the log's first line, and the put-downs' lines select what
#       they made. A wire tool (`w` alone, a wire drawn with the tool left armed, a wire or
#       a line begun, `m` with nothing selected: R-wire-*, R-w-alone, R-line-begun,
#       R-m-waiting) and every other command that waits for its first click, by its key,
#       its menu entry and its toolbar button (R-wait-*: the give-up alone against the
#       Escape key in the same state, then a log of one put-down, then a log of a click and
#       a put-down); the click modes the same. With a thing on the pointer or a shape begun
#       the door does not start, the Command window comes forward (R-held-front) and
#       everything is as it was; the next click puts the thing down and `u` takes that
#       back (R-held-*); a script's call of the runner and the door's line
#       inside a replay are not refused (R-held-not-*). From a quiet window the log runs
#       (R-quiet-*). The door's own line read inside a replay gives the tool up where its
#       file runs, and a line without its record still stops the replay (R-inside-*). A
#       tool armed in the tab that is not in front stays (R-tab-not-in-front). Everything
#       stays when the door's question is answered No (R-no). With the session log: the
#       session's own log given again in a fresh xschem ends as the session did, after a
#       wire by its key (R-relog), after `xschem wire` typed (R-relog-typed-wire*), and
#       after a refusal (R-held-relog, R-held-lines).
#   K1  (the session log) a session of fifty gestures: how many lines the log's file gains
#       and how many the Command window is told, and the lines given again in a fresh xschem
#
# Controls, green on the code before the cure too (they say what stays as it was): S2, S3, S6,
# S10, S11, F2, F4, F6; S7 and S8 are red only on a build without the test for a thing in hand
# (put_down_selects(), scheduler.c); E1 and E2 are the fixture's own. Of the line of a start:
# L1 and L4 (an older xschem reads the line as the plain `xschem unselect_all 1`), L3 and L5
# (the plain command over a copy in hand; a click's line alone), L7 (a typed start has its own
# line). Of the roads, each with `persistent_command` on and off: G-text-t-esc,
# G-symbol-sel-I-dialogcancel, G-iform-sel-noarm-esc, G-lform-sel-noname-close (nothing is let
# go), G-typed-symbol-sel-esc and G-menu-paste-sel-esc (a start with a line of its own), and
# after a text, a symbol and a net label put down the next gestures -then-click-empty,
# -then-band-empty, -then-click-V1, -then-l-line-esc and -then-u-U (each writes a line that
# says what it lets go). X5 and X8 (two separate windows: where no line of a start exists at
# all the log is what these rows ask; they are red where a start's line is written with a
# second window open). X11 (the second window closed before the start: the line was written
# there before too; red on a rule that never writes it again). G-ctx-paste-sel-put (a paste's
# own line), G-insert-sel-dialogcancel (nothing is let go) and G-ctx-menu-came (the stand-in
# was asked). Of the replay door: R-left-wire-rest-script (a script's call gives nothing up;
# red on a door that gives up more), R-no (the question answered No), R-held-not-script and
# R-held-not-inside (not refused), the rows R-quiet-* (a quiet window: red on a door that
# refuses too much), R-inside-record-quiet, R-inside-norecord and R-inside-otherfile, and
# R-tab-not-in-front; R-left-none is green since the word (rows S, F). The two roads a
# person walks through the right button's menu, G-ctx-text-nosel-put and
# G-ctx-paste-nosel-put, were green before the door's refusal was built too. K1 is red
# before this issue by its counts alone: that session's replay ended as the session there too.
#
# Seen red on the code before the cure: doc/claude/left_1915_batch/receipts/R15-A-fix.md.

set PL_SUITE [file normalize [info script]]
source [file join [file dirname [info script]] press_lines_2249.tcl]
source [file join [file dirname [info script]] scratch.tcl]
set suite_name put_down_selects_2303
source [file join [file dirname [info script]] way_down_fixture_1956.tcl]
source [file join [file dirname [info script]] in_hand_keys_2005.tcl]

if {$GUI} {
    wm geometry . {}
    set h0 -1
    for {set i 0} {$i < 40 && [winfo height .] != $h0} {incr i} { set h0 [winfo height .] ; update ; after 60 ; update }
}
set ::autosave_backup 0

# What a designer sees of the sheet, each object by its own identity: a device by its name
# and place, a text by its words, a symbol pin by its name; the selection the same way. The
# session and the fresh xschem both take this definition (it is part of the settings script).
set ST2303 {
proc pl_state {} {
    set sel {}
    foreach r [xschem selection] {
        lassign $r t n c
        switch -- $t {
            wire     { lappend sel [list wire [lrange [xschem wire_coord $n] 0 3]] }
            instance { lappend sel [list inst [xschem getprop instance $n name]] }
            pin      { lappend sel [list pin [xschem getprop instance $n name] $c] }
            text     { lappend sel [list text [xschem getprop text $n txt_ptr]] }
            rect     { lappend sel [list rect $c [xschem getprop rect $c $n name]] }
            default  { lappend sel [list $t $n $c] }
        }
    }
    set tx {} ; for {set i 0} {$i < [xschem get texts]} {incr i} { lappend tx [xschem getprop text $i txt_ptr] }
    set pins {} ; for {set i 0} {$i < [xschem get rects 5]} {incr i} { lappend pins [xschem getprop rect 5 $i name] }
    list devs [pl_devs] wires [pl_wires] texts [lsort $tx] pins [lsort $pins] sel [lsort $sel] inhand [expr {[xschem get ui_state] & ~8}]
}
}
uplevel #0 $ST2303
set U2303 "$PL_USER ; $ST2303"
proc sel2303 {} { dict get [pl_state] sel }
proc names2303 {} { pl_names [pl_state] }

# a symbol sheet beside the bench: two pins and a body
set PS [file join $scratch ps2303.sym]
set b "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\n"
append b "V {}\nS {}\nF {}\nE {}\nL 4 -40 0 -20 0 {}\nL 4 20 0 40 0 {}\nL 4 -20 -20 20 -20 {}\n"
append b "L 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}\n"
append b "B 5 -42.5 -2.5 -37.5 2.5 {name=A dir=inout}\nB 5 37.5 -2.5 42.5 2.5 {name=B dir=inout}"
wfile $PS $b
set TB_BENCH $TB

# the forms a text and a symbol ask, answered at once
# (::TXTSEQ: the text form's answers in turn, an empty one is the form closed with nothing
# typed; ::SYMRET: the file dialog's answer, empty is the dialog cancelled; ::MOVE2303: a
# place of the sheet the pointer moves over once while the text form waits, as the real form
# lets it: it waits with no grab)
set ::TXTSEQ {}
set ::MOVE2303 {}
set ::SYMRET [file join $::scratch blk.sym]
rename enter_text enter_text_2303
proc enter_text {args} {
    if {[llength $::MOVE2303]} { set at $::MOVE2303 ; set ::MOVE2303 {} ; pl_hover {*}$at }
    set ::tctx::retval hello2303
    if {[llength $::TXTSEQ]} { set ::tctx::retval [lindex $::TXTSEQ 0] ; set ::TXTSEQ [lrange $::TXTSEQ 1 end] }
    set ::props {} ; return
}
rename load_file_dialog load_file_dialog_2303
proc load_file_dialog {args} { return $::SYMRET }
# what the Command window is told: every line handed to ciw_echo is noted and handed on
set ::shown2303 {}
if {[info procs ciw_echo] ne {}} {
    rename ciw_echo ciw_echo_2303
    proc ciw_echo {line {tag {}}} { lappend ::shown2303 $line ; catch {ciw_echo_2303 $line $tag} ; return }
}
# The fresh xschem of a form's road has a display, as a designer's has (the private one this
# suite runs on): pl_fresh of press_lines_2249.tcl starts it without one, and no form opens.
set ::FRESHDISP2303 0
rename pl_fresh pl_fresh_nodisplay_2303
proc pl_fresh {lines pre post} {
    if {!$::FRESHDISP2303 || !$::GUI} { return [pl_fresh_nodisplay_2303 $lines $pre $post] }
    set d [file join $::scratch freshd_[incr ::pl_fresh_n]]
    file mkdir $d
    set lf [file join $d lines.log]
    set f [open $lf w] ; puts $f [join $lines \n] ; close $f
    set ::env(T2249_CHILD) $lf ; set ::env(T2249_BENCH) $::TB ; set ::env(T2249_DEFS) $::XSCHEM_LIBRARY_DEFS
    set ::env(T2249_PRE) $pre ; set ::env(T2249_POST) $post
    set rc [catch {exec timeout 150 [info nameofexecutable] --pipe -q --nolog \
                       --script $::PL_SUITE > [file join $d out.txt] 2>@1} err]
    foreach v {T2249_CHILD T2249_BENCH T2249_DEFS T2249_PRE T2249_POST} { unset ::env($v) }
    set out {} ; catch { set fd [open [file join $d out.txt]] ; set out [read $fd] ; close $fd }
    set clean -1 ; set end {} ; set steps {} ; set view {} ; set ::tabs2303 {}
    foreach l [split $out \n] {
        if {[regexp {^CHILD replay (\d+)$} $l -> clean]} continue
        if {[regexp {^CHILD view (.*)$} $l -> view]} continue
        if {[regexp {^CHILD end (.*)$} $l -> end]} continue
        if {[regexp {^TABS2303 (.*)$} $l -> t]} { lappend ::tabs2303 $t ; continue }
        if {[regexp {^CHILD step \d+ RAISED} $l]} { lappend steps $l ; continue }
        if {[regexp {^CHILD step \d+ (.*)$} $l -> st]} { lappend steps $st }
    }
    list [expr {!$rc}] $clean $end $steps $view
}
set NFB0 [expr {[info exists ::new_file_browser] ? $::new_file_browser : {UNSET}}]
set ::new_file_browser 0
# a line typed in the Command window
proc typed2303 {cmd} {
    if {$::GUI && [winfo exists .ciw.c.e]} {
        .ciw.c.e delete 1.0 end ; .ciw.c.e insert 1.0 $cmd ; ciw_exec
    } else {
        xschem log_action -reset ; xschem log_action -suppressecho 1
        set ::ciw_out_pending {}
        set code [catch {uplevel #0 $cmd} res]
        xschem log_action -suppressecho 0 ; ciw_log_outcome $code $cmd $res
    }
    update idletasks
}
# an entry of the menu bar picked (Tk carries out the entry's own command, as a click does)
proc pick2303 {menu label} { if {!$::GUI} return ; set m [xschem get top_path].menubar.$menu ; $m invoke [$m index $label] ; update idletasks }
proc tidy2303 {} { catch {xschem abort_operation} ; esc ; esc ; xschem unselect_all ; xschem set_modify 0 }
proc bench2303 {} { set ::TB $::TB_BENCH ; begin $::U2303 }
proc pinsheet2303 {} { set ::TB $::PS ; begin $::U2303 }

set RES {devices/res.sym 640 -260 0 0 {name=R77 value=1k}}
set TXT {640 -260 0 0 word2303 {} 0.4 1}

group S {
    # --- a symbol ---
    bench2303
    xschem select instance [pl_idx V1] ; update idletasks
    set before [sel2303]
    set rc [catch {xschem instance {*}$RES selected} res]
    set after [sel2303]
    pl_hover 640 -260 ; pl_key 65535
    check "S1 V1 selected, `xschem instance devices/res.sym 640 -260 0 0 {name=R77 value=1k} selected`: the command answers 1, V1 is let go and R77 alone is selected; the Delete key then takes R77 and keeps V1" \
        [list $before $rc $res $after [expr {{R77} in [names2303]}] [expr {{V1} in [names2303]}]] \
        [list {{inst V1}} 0 1 {{inst R77}} 0 1]
    tidy2303

    bench2303
    xschem select instance [pl_idx V1] ; update idletasks
    set rc [catch {xschem instance {*}$RES} res]
    set after [sel2303]
    pl_hover 640 -260 ; pl_key 65535
    check "S2 the same command without the word does what it did: R77 is made, V1 stays selected, the Delete key takes V1" \
        [list $rc $res $after [expr {{R77} in [names2303]}] [expr {{V1} in [names2303]}]] \
        [list 0 1 {{inst V1}} 1 0]
    tidy2303

    bench2303
    xschem select instance [pl_idx V1] ; update idletasks
    set r0 [catch {xschem instance {*}$RES 0} res0]
    set r1 [catch {xschem instance devices/res.sym 740 -260 0 0 {name=R78 value=1k} 1} res1]
    xschem redraw
    check "S3 a number in the word's place (the form for many instances) does what it did: both are made, V1 stays selected" \
        [list $r0 $res0 $r1 $res1 [sel2303] [expr {{R77} in [names2303]}] [expr {{R78} in [names2303]}]] \
        [list 0 1 0 1 {{inst V1}} 1 1]
    tidy2303

    bench2303
    set n0 [xschem get instances]
    xschem instance {*}$RES selected
    set made [list [sel2303] [xschem get instances]]
    pl_key 117
    set undone [list [expr {{R77} in [names2303]}] [xschem get instances]]
    pl_key 85 1
    check "S4 with nothing selected the thing made is selected; `u` takes it away and `U` brings it back" \
        [list $made $undone [expr {{R77} in [names2303]}]] \
        [list [list {{inst R77}} [expr {$n0 + 1}]] [list 0 $n0] 1]
    tidy2303

    # --- a text ---
    bench2303
    xschem select instance [pl_idx V1] ; xschem select instance [pl_idx RD] ; update idletasks
    set before [sel2303]
    set rc [catch {xschem text {*}$TXT selected} res]
    set after [sel2303]
    pl_hover 640 -260 ; pl_key 65535
    set st [pl_state]
    check "S5 V1 and RD selected, `xschem text 640 -260 0 0 word2303 {} 0.4 1 selected`: both are let go and the text alone is selected; the Delete key then takes the text and keeps both devices" \
        [list $before $rc $after [dict get $st texts] [expr {{V1} in [pl_names $st]}] [expr {{RD} in [pl_names $st]}]] \
        [list {{inst RD} {inst V1}} 0 {{text word2303}} {} 1 1]
    tidy2303

    bench2303
    xschem select instance [pl_idx V1] ; update idletasks
    set r0 [catch {xschem text {*}$TXT} res]
    set a0 [sel2303]
    set r1 [catch {xschem text 700 -260 0 0 other2303 {} 0.4 1 else} res]
    check "S6 the text's command without the word, and with another word after it, does what it did: the text is made, V1 stays selected" \
        [list $r0 $a0 $r1 [sel2303] [dict get [pl_state] texts]] \
        [list 0 {{inst V1}} 0 {{inst V1}} {other2303 word2303}]
    tidy2303

    # --- a thing in hand: the thing is made, the hand is left alone ---
    bench2303
    set n0 [xschem get instances]
    copy_paste
    set hand0 [list [bit 256] [xschem get lastsel]]
    set rc [catch {xschem instance {*}$RES selected} res]
    set hand1 [list [bit 256] [xschem get lastsel] [xschem get instances]]
    esc
    set st [pl_state]
    check "S7 RD's copy in hand by Ctrl-c and Ctrl-v, then `xschem instance ... selected`: R77 is made, the copy is still in hand and still what is selected; Escape gives the copy up and R77 stays" \
        [list $hand0 $rc $hand1 [dict get $st inhand] [expr {{R77} in [pl_names $st]}] [llength [dict get $st devs]]] \
        [list {1 1} 0 [list 1 1 [expr {$n0 + 2}]] 0 1 [expr {$n0 + 1}]]
    tidy2303

    bench2303
    pl_hover 620 -280 ; pl_key 116 ; pl_hover 640 -200
    set hand0 [list [bit 32] [sel2303]]
    set rc [catch {xschem text {*}$TXT selected} res]
    set hand1 [list [bit 32] [sel2303]]
    esc
    check "S8 a text in hand by `t`, then `xschem text ... selected`: the second text is made, the first is still in hand and still what is selected; Escape gives the first up and the second stays" \
        [list $hand0 $rc $hand1 [dict get [pl_state] texts] [dict get [pl_state] inhand]] \
        [list {1 {{text hello2303}}} 0 {1 {{text hello2303}}} word2303 0]
    tidy2303

    # --- a symbol pin, on a symbol sheet ---
    pinsheet2303
    xschem select rect 5 0 ; update idletasks
    set before [sel2303]
    set rc [catch {xschem add_symbol_pin 100 100 P9 in 0 1 selected} res]
    set after [sel2303]
    pl_hover 100 100 ; pl_key 65535
    set st [pl_state]
    check "S9 on a symbol sheet, pin A selected, `xschem add_symbol_pin 100 100 P9 in 0 1 selected`: A is let go, the new pin and its name are the selection; the Delete key then takes the new pin and keeps A" \
        [list $before $rc $after [dict get $st pins] [dict get $st texts]] \
        [list {{rect 5 A}} 0 {{rect 5 P9} {text P9}} {A B} {}]
    tidy2303

    pinsheet2303
    xschem select rect 5 0 ; update idletasks
    set rc [catch {xschem add_symbol_pin 100 100 P9 in 0 1} res]
    check "S10 the pin's command without the word does what it did: the pin is made, A stays selected" \
        [list $rc [sel2303] [dict get [pl_state] pins]] [list 0 {{rect 5 A}} {A B P9}]
    tidy2303

    # --- a symbol that is refused (a symbol sheet takes no instance): nothing is let go ---
    pinsheet2303
    xschem select rect 5 0 ; update idletasks
    set rc [catch {xschem instance devices/res.sym 100 100 0 0 {name=R9 value=1k} selected} res]
    check "S11 on a symbol sheet, pin A selected, `xschem instance ... selected`: the symbol is refused as before (the command answers 0, no device is made) and A stays selected" \
        [list $rc $res [xschem get instances] [sel2303]] [list 0 0 0 {{rect 5 A}}]
    tidy2303
    set ::TB $::TB_BENCH
}

# lines given to a fresh xschem by the door's own runner: {started, clean, the end, the state
# after the Delete key}
proc fresh2303 {lines} {
    lassign [pl_fresh $lines $::U2303 {{pl_hover 640 -260 ; pl_key 65535}}] ran clean end steps
    list $ran $clean [dict get $end sel] [pl_names $end] [dict get $end texts] [pl_names [lindex $steps 0]] [dict get [lindex $steps 0] texts]
}
group F {
    set ::TB $::TB_BENCH
    fresh
    set all [lsort [names2303]]
    set noV1 [lsearch -all -inline -not -exact $all V1]
    set with77 [lsort [concat $all R77]]
    set no77V1 [lsort [concat $noV1 R77]]
    check "F1 `xschem select_at 0 0`, then the symbol's line with the word, in a fresh xschem: the replay ends clean with R77 alone selected; the Delete key takes R77 and keeps V1" \
        [fresh2303 [list {xschem select_at 0 0} "xschem instance $RES selected"]] \
        [list 1 1 {{inst R77}} $with77 {} $all {}]
    check "F2 the same two lines as a log of before wrote them, without the word: the replay ends as it did, with V1 selected and R77 made; the Delete key takes V1" \
        [fresh2303 [list {xschem select_at 0 0} "xschem instance $RES"]] \
        [list 1 1 {{inst V1}} $with77 {} $no77V1 {}]
    check "F3 `xschem select_at 0 0`, then the text's line with the word, in a fresh xschem: the replay ends clean with the text alone selected; the Delete key takes the text and keeps V1" \
        [fresh2303 [list {xschem select_at 0 0} "xschem text $TXT selected"]] \
        [list 1 1 {{text word2303}} $all word2303 $all {}]
    check "F4 the same two lines without the word: the replay ends as it did, with V1 selected and the text made; the Delete key takes V1" \
        [fresh2303 [list {xschem select_at 0 0} "xschem text $TXT"]] \
        [list 1 1 {{inst V1}} $all word2303 $noV1 word2303]
    # the pin's line, on the symbol sheet
    set ::TB $::PS
    lassign [pl_fresh [list {xschem select rect 5 0} {xschem add_symbol_pin 100 100 P9 in 0 1 selected}] $::U2303 {{pl_hover 100 100 ; pl_key 65535}}] ran clean end steps
    check "F5 on the symbol sheet, `xschem select rect 5 0`, then the pin's line with the word, in a fresh xschem: the replay ends clean with the new pin and its name selected and pin A let go; the Delete key takes the new pin and keeps A" \
        [list $ran $clean [dict get $end sel] [dict get $end pins] [dict get [lindex $steps 0] pins]] \
        [list 1 1 {{rect 5 P9} {text P9}} {A B P9} {A B}]
    lassign [pl_fresh [list {xschem select rect 5 0} {xschem add_symbol_pin 100 100 P9 in 0 1}] $::U2303 {{pl_hover 100 100 ; pl_key 65535}}] ran clean end steps
    check "F6 the same two lines without the word: the replay ends as it did, with pin A selected and the new pin made; the Delete key takes A" \
        [list $ran $clean [dict get $end sel] [dict get $end pins] [dict get [lindex $steps 0] pins]] \
        [list 1 1 {{rect 5 A}} {A B P9} {B P9}]
    set ::TB $::TB_BENCH
}

group W {
    if {[logfile] eq {}} {
        puts "skip: A2303-W rows, the session's own lines and their replay -- the log is off here (--nolog); they run with --logdir and on the display lane of the full regression"
    } else {
        # one key further on, the same in the session and in the fresh xschem: `m` and a click
        # 60 right and 60 down, the Delete key, `u`, `u`, `U`
        set FURTHER {
            {pl_hover 640 -260 ; pl_key 109 ; pl_hover 700 -200 ; pl_click 700 -200}
            {pl_hover 700 -200 ; pl_key 65535}
            {pl_key 117}
            {pl_key 117}
            {pl_key 85 1}
        }
        # kind, the sheet, the start, the last line's pattern, the lines the log gains without
        # a selection before (with one: one more, the click's), what the session ends with
        # (the net label's line is matched as `*lab_wire*`: this session has a registry that
        # defines the library `devices`, and since issue 2384 the editor's own symbols are
        # named through it, `devices/lab_wire`, where the walk named the file `lab_wire.sym`)
        set KINDS {
            text-key      bench {pl_hover 620 -280 ; pl_key 116}        {xschem text 640 -260 0 0 hello2303 {} 0.4 1 selected} 1 {{text hello2303}}
            symbol-key    bench {pl_hover 620 -280 ; pl_key 73 1}       {xschem instance *blk.sym 640 -260 0 0 * selected} 1 {{inst x2}}
            label-key     bench {pl_hover 620 -280 ; pl_key 76 9}       {xschem instance *lab_wire* 640 -260 0 0 * selected} 1 {{inst p1}}
            text-typed    bench {typed2303 {xschem place_text}}         {xschem text 640 -260 0 0 hello2303 {} 0.4 1 selected} 3 {{text hello2303}}
            symbol-typed  bench {typed2303 {xschem place_symbol colib/blk.sym}} {xschem instance *blk.sym 640 -260 0 0 * selected} 3 {{inst x2}}
            schpin-typed  bench {typed2303 {xschem add_sch_pin -place}} {xschem instance * 640 -260 0 0 * selected} 3 {{inst p1}}
            sympin-cmd    pins  {set ::pin_new_name P9 ; set ::pin_new_dir in ; xschem add_symbol_pin -place} {xschem add_symbol_pin 640 -260 P9 in 0 1 selected} 1 {{rect 5 P9} {text P9}}
            sympin-typed  pins  {set ::pin_new_name P9 ; set ::pin_new_dir in ; typed2303 {xschem add_symbol_pin -place}} {xschem add_symbol_pin 640 -260 P9 in 0 1 selected} 3 {{rect 5 P9} {text P9}}
        }
        # the user's settings (the Cadence keys), and the other profile (the stock keys and mouse)
        foreach {prof settings} [list user $U2303 stock "$PL_STOCK ; $ST2303"] {
            foreach {kind sheet start pat nlines made} $KINDS {
                foreach {variant pre extra} {sel {pl_click 0 0} 1 nosel {} 0} {
                    if {$sheet eq {pins}} { set ::TB $::PS ; if {$variant eq {sel}} { set pre {pl_click -40 0} } } else { set ::TB $::TB_BENCH }
                    set steps "$pre ; $start ; pl_hover 640 -260 ; pl_click 640 -260"
                    set r [session $settings $steps $FURTHER]
                    lassign [parts $r] lines sess more
                    set last [lindex $lines end]
                    set ok [same $r]
                    if {!$ok} { puts "FAIL-why: A2303-W $prof $kind $variant: [why $r]" }
                    check "W-$prof-$kind-$variant ($prof settings; [expr {$variant eq {sel} ? {an object clicked first} : {nothing selected}}]; $kind; put down at 640 -260): the put-down's line is `$pat` and the log gained [expr {$nlines + $extra}] line(s), none more than before the word; the session ends with the thing put down alone selected (`$made`) and nothing in hand; the lines given again here and in a fresh xschem end as the session did, and so do `m` with a click, the Delete key, `u`, `u`, `U` after them" \
                        [list [string match $pat $last] [llength $lines] [string match $made [dict get $sess sel]] [dict get $sess inhand] $ok] \
                        [list 1 [expr {$nlines + $extra}] 1 0 1]
                    tidy2303
                }
            }
        }
        uplevel #0 $PL_USER ; xschem set intuitive_interface 1
        set ::TB $::TB_BENCH
        # a net label put down ON a wire, which is cut there: the label is still the thing selected
        foreach {variant pre extra} {sel {pl_click 350 0} 1 nosel {} 0} {
            set steps "$pre ; pl_hover 620 -280 ; pl_key 76 9 ; pl_hover 0 -60 ; pl_click 0 -60"
            set r [session $U2303 $steps {{pl_hover 0 -60 ; pl_key 65535} {pl_key 117} {pl_key 117} {pl_key 85 1}}]
            lassign [parts $r] lines sess more
            set ok [same $r]
            if {!$ok} { puts "FAIL-why: A2303-W label on a wire $variant: [why $r]" }
            check "W-user-label-on-wire-$variant ([expr {$variant eq {sel} ? {RD clicked first} : {nothing selected}}]; a net label by its key, put down on V1's upper wire at 0 -60): the put-down's line is `xschem instance *lab_wire* 0 -60 0 0 * selected`, the log gained [expr {1 + $extra}] line(s), the session ends with the label alone selected; the lines given again here and in a fresh xschem end as the session did (the wires too), and so do the Delete key, `u`, `u`, `U` after them" \
                [list [string match {xschem instance *lab_wire* 0 -60 0 0 * selected} [lindex $lines end]] [llength $lines] [dict get $sess sel] $ok] \
                [list 1 [expr {1 + $extra}] {{inst p1}} 1]
            tidy2303
        }
    }
}

# ── the one line of a start that let the selection go and ended in no put-down ──────────
set START2303 {xschem unselect_all 1 start}
proc nstart2303 {lines} { llength [lsearch -all -exact $lines $::START2303] }
group L {
    bench2303
    xschem select instance [pl_idx V1] ; xschem select instance [pl_idx RD] ; update idletasks
    set before [sel2303] ; set m0 [xschem get modified] ; set n0 [xschem get instances]
    set rc [catch {xschem unselect_all 1 start} res]
    set after [sel2303] ; set m1 [xschem get modified]
    pl_key 117
    check "L1 V1 and RD selected, `xschem unselect_all 1 start`: both are let go, the sheet is not marked changed, and `u` after it finds no step (the devices are as they were)" \
        [list $before $rc $after [expr {$m1 == $m0}] [xschem get instances] [sel2303]] \
        [list {{inst RD} {inst V1}} 0 {} 1 $n0 {}]
    tidy2303

    bench2303
    set n0 [xschem get instances]
    copy_paste
    set hand0 [list [bit 256] [xschem get lastsel] [xschem get instances]]
    set rc [catch {xschem unselect_all 1 start} res]
    set hand1 [list [bit 256] [xschem get lastsel] [xschem get instances]]
    esc
    check "L2 RD's copy in hand by Ctrl-c and Ctrl-v, then `xschem unselect_all 1 start`: nothing is done, the copy is still in hand and still what is selected; Escape gives the copy up and no device more is on the sheet" \
        [list $hand0 $rc $hand1 [dict get [pl_state] inhand] [xschem get instances]] \
        [list [list 1 1 [expr {$n0 + 1}]] 0 [list 1 1 [expr {$n0 + 1}]] 0 $n0]
    tidy2303

    bench2303
    set n0 [xschem get instances]
    copy_paste
    xschem unselect_all
    set left [list [bit 256] [xschem get instances]]
    check "L3 the control of L2: the same copy in hand and the plain `xschem unselect_all`: the copy's bit is down and the copy stays on the sheet, which is why the line of a start is another word" \
        $left [list 0 [expr {$n0 + 1}]]
    xschem undo ; tidy2303

    set ::TB $::TB_BENCH
    fresh
    set all [lsort [names2303]]
    check "L4 `xschem select_at 0 0`, then `xschem unselect_all 1 start`, in a fresh xschem: the replay ends clean with nothing selected; the Delete key takes nothing" \
        [fresh2303 [list {xschem select_at 0 0} $START2303]] [list 1 1 {} $all {} $all {}]
    check "L5 the control of L4: `xschem select_at 0 0` alone ends with V1 selected, and the Delete key takes V1" \
        [fresh2303 [list {xschem select_at 0 0}]] [list 1 1 {{inst V1}} $all {} [lsearch -all -inline -not -exact $all V1] {}]

    if {[logfile] eq {}} {
        puts "skip: A2303-L6 to L12, where and when the line is written -- the log is off here (--nolog); they run with --logdir and on the display lane of the full regression"
    } else {
        # the key `t` with its form closed and nothing typed: the selection is let go, nothing comes in hand
        bench2303
        xschem log_action {# end of the steps} ; set n0 [logsize] ; set ::shown2303 {}
        pl_click 0 0 ; set ::TXTSEQ {{}} ; pl_hover 620 -280 ; pl_key 116 ; update idletasks
        set st [list [sel2303] [dict get [pl_state] inhand]]
        set early [nstart2303 [loggained $n0]]
        pl_hover 700 -100
        xschem log_action {# end of the steps}
        set lines [loggained $n0]
        check "L6 V1 clicked, `t`, the text form closed with nothing typed: nothing is selected and nothing is in hand; the log's file has no line for it yet, and with the next line of the log it has the click's line and then `xschem unselect_all 1 start`, once; the Command window was told the click's line and not that one" \
            [list $st $early [llength $lines] [string match {xschem select_at *} [lindex $lines 0]] [lindex $lines 1] \
                 [llength [lsearch -all -glob $::shown2303 {xschem select_at *}]] [llength [lsearch -all -glob $::shown2303 {xschem unselect_all*}]]] \
            [list {{} 0} 0 2 1 $START2303 1 0]
        tidy2303

        # the next line of the log comes with no event of the drawing area between (a tab's
        # button, a form's button, a script): it is not taken for the line of that start
        bench2303
        xschem log_action {# end of the steps} ; set n0 [logsize]
        pl_click 0 0 ; set ::TXTSEQ {{}} ; pl_hover 620 -280 ; pl_key 116 ; update idletasks
        xschem log_action {xschem get schname}
        set lines [loggained $n0]
        check "L10 V1 clicked, `t`, the text form closed with nothing typed, then a live line written at once, with no event of the drawing area between: `xschem unselect_all 1 start` stands before that line, after the click's" \
            [list [llength $lines] [string match {xschem select_at *} [lindex $lines 0]] [lrange $lines 1 end]] \
            [list 3 1 [list $START2303 {xschem get schname}]]
        tidy2303

        # a door that begins (`xschem log_action -reset`) and never asks `-emitted` (the ASE-L
        # keys: ase::ui::run_key_logged; a command that raised) is over at the next event of the
        # drawing area: the key's start after it is not a start inside that door's command, and
        # a later question with no line since does not take its mark off
        bench2303
        xschem log_action {# end of the steps} ; set n0 [logsize]
        pl_click 0 0
        xschem log_action -reset
        set ::TXTSEQ {{}} ; pl_hover 620 -280 ; pl_key 116 ; update idletasks
        set st [list [sel2303] [dict get [pl_state] inhand]]
        set em [xschem log_action -emitted]
        xschem log_action {xschem get schname}
        set lines [loggained $n0]
        check "L12 V1 clicked; `xschem log_action -reset` with no question and no line after it; then `t` and the text form closed with nothing typed (V1 is let go); then `xschem log_action -emitted` is asked (nothing was logged) and a live line written at once, with no event of the drawing area between: `xschem unselect_all 1 start` stands before that line, after the click's" \
            [list $st $em [llength $lines] [string match {xschem select_at *} [lindex $lines 0]] [lrange $lines 1 end]] \
            [list {{} 0} 0 3 1 [list $START2303 {xschem get schname}]]
        tidy2303

        # a door whose command writes its line BEFORE it lets the selection go (`xschem
        # create_instance` on a cell: the form's line first, a comment, then the symbol in hand): that door
        # writes no line of its own after the command, so the next live line is not that start's
        if {$::GUI} {
            bench2303
            xschem log_action {# end of the steps} ; set n0 [logsize]
            pl_click 0 0 ; pl_hover 620 -280
            xschem log_action -reset ; xschem create_instance {colib blk symbol} ; update idletasks
            set em [xschem log_action -emitted]
            set st [list [expr {[lsearch -glob [sel2303] *V1*] < 0}] [expr {[dict get [pl_state] inhand] != 0}]]
            xschem log_action {xschem get schname}
            set lines [loggained $n0]
            check "L11 V1 clicked, a door runs `xschem create_instance` on a cell between `xschem log_action -reset` and `-emitted` (the command wrote its line, the comment of its form's opening since issue 2329, then took the symbol in hand and let V1 go; the door writes none), then a live line at once: `xschem unselect_all 1 start` stands before that line" \
                [list $em $st [llength $lines] [string match {xschem select_at *} [lindex $lines 0]] [lrange $lines 1 end]] \
                [list 1 {1 1} 4 1 [list {# form opened: xschem create_instance} $START2303 {xschem get schname}]]
            catch {ciform::canvas_escape} ; update idletasks
            tidy2303
        } else {
            puts "skip: A2303-L11, a door whose command writes its line before it lets the selection go -- the instance form needs a display"
        }

        # the same start with a line of its own: typed in the Command window
        bench2303
        xschem log_action {# end of the steps} ; set n0 [logsize]
        pl_click 0 0 ; set ::TXTSEQ {{}} ; typed2303 {xschem place_text}
        set st [sel2303]
        pl_hover 700 -100
        xschem log_action {# end of the steps}
        set lines [loggained $n0]
        check "L7 V1 clicked, `xschem place_text` typed in the Command window, the text form closed with nothing typed: nothing is selected, and the log has the click's line and the typed line and no `xschem unselect_all 1 start` (the typed line, given again, lets the selection go itself)" \
            [list $st [nstart2303 $lines] [lindex $lines end]] [list {} 0 {xschem place_text}]
        tidy2303

        # the line given again by a typed `source` writes itself to the file again, and is not shown
        bench2303
        xschem select instance [pl_idx V1] ; update idletasks
        xschem log_action {# end of the steps} ; set n0 [logsize] ; set ::shown2303 {}
        xschem unselect_all 1 start
        xschem log_action {# end of the steps}
        set l1 [loggained $n0]
        set n0 [logsize]
        xschem unselect_all 1 start
        xschem log_action {# end of the steps}
        check "L8 V1 selected, `xschem unselect_all 1 start` given by a script: the log's file gains that line, with the word, and the Command window is not told; given once more with nothing selected it writes nothing" \
            [list $l1 [llength [lsearch -all -glob $::shown2303 {xschem unselect_all*}]] [loggained $n0]] [list [list $START2303] 0 {}]
        tidy2303

        # xschem ends: a fresh xschem with its own log folder, V1 selected, `t` and its form closed, then `exit`
        set d [file join $::scratch end2303] ; file mkdir $d
        set sc [file join $d end.tcl]
        wfile $sc "set ::autosave_backup 0 ; set ::no_recent_files 1\nxschem load [list $::TB_BENCH]\nxschem zoom_full\nproc enter_text {args} { set ::tctx::retval {} ; set ::props {} ; return }\nxschem select instance 0 ; update idletasks\nputs \"END2303 sel \[xschem get lastsel\]\"\nxschem callback .drw 6 300 300 0 0 0 0\nxschem callback .drw 2 300 300 116 0 0 0\nupdate idletasks\nputs \"END2303 after \[xschem get lastsel\] \[xschem get ui_state\]\"\nxschem set_modify 0\nexit 0\n"
        set rc [catch {exec timeout 150 [info nameofexecutable] --pipe -q --logdir $d --script $sc > [file join $d out.txt] 2>@1} err]
        set out {} ; catch { set fd [open [file join $d out.txt]] ; set out [read $fd] ; close $fd }
        set endlines {}
        foreach lf [glob -nocomplain -directory $d Xschem.log*] {
            set fd [open $lf] ; foreach l [split [read $fd] \n] { if {[string trim $l] ne {} && ![string match {#*} $l]} { lappend endlines $l } } ; close $fd
        }
        check "L9 a fresh xschem with a session log of its own: a device selected by a script, `t`, the text form closed with nothing typed, then xschem ends: the last live line of its log is `xschem unselect_all 1 start`, once" \
            [list $rc [regexp {END2303 sel 1} $out] [regexp {END2303 after 0 0} $out] [nstart2303 $endlines] [lindex $endlines end]] \
            [list 0 1 1 1 $START2303]
    }
}

# ── the roads: a session lets the selection go and no put-down follows ──────────────────
# One road: the session by keys and presses (the user's settings, persistent_command as told),
# its lines given again in a fresh xschem, then the Delete key in both. Answers {the fresh
# xschem ran and its replay was clean, its end is the session's, after the Delete key too,
# the count of `xschem unselect_all 1 start` among the session's lines, the count of them all}.
# (A2303_WHY=1 in the environment prints every road's lines.)
set ::WHY2303 [expr {[info exists ::env(A2303_WHY)] && $::env(A2303_WHY) == 1}]
# the middle of the bench's first wire (where a net label of the form is put down)
proc wiremid2303 {} { lassign [lindex [pl_wires] 0] a b c d ; return [list [expr {($a + $c) / 2.0}] [expr {($b + $d) / 2.0}]] }
# the right button pressed and released at a place of the sheet; the menu that comes is
# answered by the roads' stand-in with the entry `n`
set ::CTX2303 0 ; set ::CTXN2303 0
proc ctx2303 {n x y} {
    lassign [pl_scr $x $y] sx sy ; set ::PL_LAST [list $sx $sy] ; set ::CTX2303 $n
    xschem callback .drw 6 $sx $sy 0 0 0 0
    xschem callback .drw 4 $sx $sy 0 3 0 0 ; xschem callback .drw 5 $sx $sy 0 3 0 1024 ; update idletasks
}
proc road2303 {name persist sheet disp steps {more {}}} {
    set ::TB [expr {$sheet eq {pins} ? $::PS : $::TB_BENCH}]
    set ::TXTSEQ {} ; set ::SYMRET [file join $::scratch blk.sym] ; set ::MOVE2303 {} ; set ::ROADLINES2303 {}
    set ::FRESHDISP2303 $disp
    set rc [catch {session "$::PL_USER ; set ::persistent_command $persist ; $::ST2303 ; $more" $steps {{pl_hover 640 -260 ; pl_key 65535}}} r]
    set ::FRESHDISP2303 0 ; set ::MOVE2303 {}
    catch {ciform::escape} ; catch {destroy .addpin} ; catch {addlabel::escape} ; catch {xschem abort_operation} ; esc ; esc
    set ::TXTSEQ {} ; set ::SYMRET [file join $::scratch blk.sym]
    if {$rc} { puts "FAIL-why: A2303-G $name p$persist RAISED $r" ; return [list raised] }
    lassign [dict get $r child] ran clean cend csteps
    set ::ROADLINES2303 [nopick [dict get $r lines]]
    set sess [dict get $r sess] ; set sm [lindex [dict get $r more] 0] ; set cm [lindex $csteps 0]
    set got [list [expr {$ran && $clean == 1}] [expr {$sess eq $cend}] [expr {$sm eq $cm}] [nstart2303 [dict get $r lines]] [llength [dict get $r lines]]]
    if {[lrange $got 0 2] ne {1 1 1} || $::WHY2303} {
        puts "[expr {[lrange $got 0 2] ne {1 1 1} ? {FAIL-why} : {lines-of}}]: A2303-G $name p$persist: lines {[nopick [dict get $r lines]]} ; the end: session sel {[dict get $sess sel]} in hand [dict get $sess inhand], fresh sel {[expr {$cend eq {} ? {?} : [dict get $cend sel]}]} ; after Delete: session {[pl_names $sm]} fresh {[expr {$cm eq {} ? {?} : [pl_names $cm]}]}"
    }
    return $got
}
group G {
    if {[logfile] eq {}} {
        puts "skip: A2303-G rows, the roads of a start that lets the selection go with no put-down after it -- the log is off here (--nolog); they run with --logdir and on the display lane of the full regression"
    } else {
        set I1 {pl_hover 620 -280 ; xschem create_instance {colib blk symbol} ; update ; pl_hover 640 -260 ; pl_click 640 -260 ; ciform::after_drop 1 ; update}
        set P1 {pl_hover 620 -280 ; addpin::open ; update ; set ::addpin::name {PA PB} ; addpin::start_pass ; update ; pl_hover 640 -260 ; pl_click 640 -260 ; addpin::after_drop 1 ; update}
        set T1 {pl_hover 620 -280 ; pl_key 116 ; pl_hover 640 -260 ; pl_click 640 -260 ; update}
        set S1 {pl_hover 620 -280 ; pl_key 73 1 ; pl_hover 640 -260 ; pl_click 640 -260 ; update}
        # name, the sheet, 1 = a form's road (the fresh xschem has a display), the lines
        # `xschem unselect_all 1 start` the session writes, all the lines it writes, what the
        # designer does, the steps
        set ROADS [list \
            iform-drop-esc        bench 1 1 3 "the instance form: a symbol put down, Escape on the sheet" "$I1 ; pl_hover 700 -100 ; ciform::canvas_escape ; update" \
            iform-sel-drop-esc    bench 1 1 4 "V1 clicked, the instance form: a symbol put down, Escape on the sheet" "pl_click 0 0 ; $I1 ; pl_hover 700 -100 ; ciform::canvas_escape ; update" \
            iform-drop-drop-esc   bench 1 1 4 "the instance form: two symbols put down, Escape" "$I1 ; pl_hover 760 -260 ; pl_click 760 -260 ; ciform::after_drop 1 ; update ; pl_hover 700 -100 ; ciform::canvas_escape ; update" \
            iform-drop-u          bench 1 1 4 "the instance form: a symbol put down, then `u` gives the next one up" "$I1 ; pl_hover 700 -100 ; pl_key 117 ; update" \
            iform-drop-delete     bench 1 1 3 "the instance form: a symbol put down, then the Delete key gives the next one up" "$I1 ; pl_hover 700 -100 ; pl_key 65535 ; update" \
            iform-drop-close      bench 1 1 3 "the instance form: a symbol put down, then the form's Close" "$I1 ; pl_hover 700 -100 ; ciform::escape ; update" \
            iform-drop-destroy    bench 1 1 3 "the instance form: a symbol put down, then the form's window destroyed" "$I1 ; pl_hover 700 -100 ; destroy .ciform ; update" \
            iform-drop-w-esc      bench 1 1 3 "the instance form: a symbol put down, then `w` and Escape" "$I1 ; pl_hover 700 -100 ; pl_key 119 ; update ; pl_key 65307 ; update ; catch {ciform::canvas_escape}" \
            iform-drop-w-wire-esc bench 1 1 4 "the instance form: a symbol put down, then `w`, a wire drawn, Escape" "$I1 ; pl_hover 700 -100 ; pl_key 119 ; pl_click 700 -100 ; pl_hover 800 -100 ; pl_click 800 -100 ; pl_key 65307 ; update ; catch {ciform::canvas_escape}" \
            iform-drop-rearm-esc  bench 1 1 3 "the instance form: a symbol put down, a field changed, Escape" "$I1 ; pl_hover 700 -100 ; ciform::on_change ; update ; pl_hover 720 -100 ; ciform::canvas_escape ; update" \
            iform-fields-drop-drop-esc bench 1 1 4 "`xschem create_instance` as the key `i` calls it, the form's fields then set, two symbols put down, Escape" "pl_hover 620 -280 ; xschem create_instance ; update ; ciform::set_lcv colib blk symbol ; update ; pl_hover 640 -260 ; pl_click 640 -260 ; ciform::after_drop 1 ; update ; pl_hover 760 -260 ; pl_click 760 -260 ; ciform::after_drop 1 ; update ; pl_hover 700 -100 ; ciform::canvas_escape ; update" \
            iform-sel-arm-esc     bench 1 1 3 "V1 clicked, the instance form with a symbol in hand, Escape" "pl_click 0 0 ; pl_hover 620 -280 ; xschem create_instance {colib blk symbol} ; update ; pl_hover 640 -260 ; ciform::canvas_escape ; update" \
            iform-sel-arm-close   bench 1 1 3 "V1 clicked, the instance form with a symbol in hand, the form's Close" "pl_click 0 0 ; pl_hover 620 -280 ; xschem create_instance {colib blk symbol} ; update ; pl_hover 640 -260 ; ciform::escape ; update" \
            iform-sel-noarm-esc   bench 1 0 2 "V1 clicked, the instance form opened on a cell that is not there (nothing comes in hand, V1 stays selected), Escape" "pl_click 0 0 ; pl_hover 620 -280 ; xschem create_instance {nolib nocell symbol} ; update ; ciform::canvas_escape ; update" \
            addpin-queue-runs-out bench 1 0 2 "the Add Pin form with two names: both pins put down" "$P1 ; pl_hover 760 -260 ; pl_click 760 -260 ; addpin::after_drop 1 ; update" \
            addpin-drop-esc       bench 1 1 2 "the Add Pin form with two names: one pin put down, Escape on the sheet" "$P1 ; pl_hover 700 -100 ; addpin::canvas_escape ; update" \
            addpin-sel-drop-esc   bench 1 1 3 "V1 clicked, the Add Pin form with two names: one pin put down, Escape" "pl_click 0 0 ; $P1 ; pl_hover 700 -100 ; addpin::canvas_escape ; update" \
            addpin-sel-arm-esc    bench 1 1 2 "V1 clicked, the Add Pin form with a pin in hand, Escape" "pl_click 0 0 ; pl_hover 620 -280 ; addpin::open ; update ; set ::addpin::name {PA PB} ; addpin::start_pass ; update ; pl_hover 640 -260 ; addpin::canvas_escape ; update" \
            sympin-queue-runs-out pins 1 0 2 "a symbol sheet, the Add Pin form with two names: both pins put down" "$P1 ; pl_hover 760 -260 ; pl_click 760 -260 ; addpin::after_drop 1 ; update" \
            sympin-drop-esc       pins 1 1 2 "a symbol sheet, the Add Pin form with two names: one pin put down, Escape" "$P1 ; pl_hover 700 -100 ; addpin::canvas_escape ; update" \
            sympin-sel-drop-esc   pins 1 1 3 "a symbol sheet, pin A clicked, the Add Pin form with two names: one pin put down, Escape" "pl_click -40 0 ; $P1 ; pl_hover 700 -100 ; addpin::canvas_escape ; update" \
            sympin-drop-close     pins 1 1 2 "a symbol sheet, the Add Pin form with two names: one pin put down, the form's Close" "$P1 ; pl_hover 700 -100 ; addpin::escape ; update" \
            text-drop             bench 0 0 1 "a text put down by `t`" "$T1" \
            text-sel-drop         bench 0 0 2 "V1 clicked, a text put down by `t`" "pl_click 0 0 ; $T1" \
            text-drop-esc         bench 0 0 1 "a text put down by `t`, Escape" "$T1 ; pl_hover 700 -100 ; pl_key 65307 ; update" \
            text-sel-drop-esc     bench 0 0 2 "V1 clicked, a text put down by `t`, Escape" "pl_click 0 0 ; $T1 ; pl_hover 700 -100 ; pl_key 65307 ; update" \
            text-t-esc            bench 0 0 0 "nothing selected, `t`, Escape" "pl_hover 620 -280 ; pl_key 116 ; pl_hover 640 -260 ; pl_key 65307 ; update" \
            text-sel-t-esc        bench 0 1 2 "V1 clicked, `t`, Escape" "pl_click 0 0 ; pl_hover 620 -280 ; pl_key 116 ; pl_hover 640 -260 ; pl_key 65307 ; update" \
            text-sel-t-formcancel bench 0 1 2 "V1 clicked, `t`, the text form closed with nothing typed" "pl_click 0 0 ; set ::TXTSEQ {{}} ; pl_hover 620 -280 ; pl_key 116 ; update" \
            symbol-sel-I-dialogcancel bench 0 0 1 "V1 clicked, Shift-I, the file dialog cancelled (V1 stays selected)" "pl_click 0 0 ; set ::SYMRET {} ; pl_hover 620 -280 ; pl_key 73 1 ; update" \
            symbol-sel-I-esc      bench 0 1 2 "V1 clicked, Shift-I, Escape" "pl_click 0 0 ; pl_hover 620 -280 ; pl_key 73 1 ; update ; pl_hover 640 -260 ; pl_key 65307 ; update" \
            label-sel-key-esc     bench 0 1 2 "V1 clicked, the net label key, Escape" "pl_click 0 0 ; pl_hover 620 -280 ; pl_key 76 9 ; update ; pl_hover 640 -260 ; pl_key 65307 ; update" \
            paste-sel-ctrlv-esc   bench 0 1 4 "RD clicked, Ctrl-c, V1 clicked, Ctrl-v, Escape" "pl_click 350 0 ; pl_key 99 4 ; pl_click 0 0 ; pl_hover 620 -280 ; pl_key 118 4 ; update ; pl_hover 640 -260 ; pl_key 65307 ; update" \
            text-then-t-formcancel bench 0 1 2 "a text put down by `t`, `t` again, the text form closed with nothing typed" "set ::TXTSEQ {hello2303 {}} ; $T1 ; pl_hover 700 -100 ; pl_key 116 ; update" \
            symbol-then-t-formcancel bench 0 1 2 "a symbol put down by Shift-I, `t`, the text form closed with nothing typed" "set ::TXTSEQ {{}} ; $S1 ; pl_hover 700 -100 ; pl_key 116 ; update" \
            text-then-I-dialogcancel bench 0 0 1 "a text put down by `t`, Shift-I, the file dialog cancelled (the text stays selected)" "$T1 ; set ::SYMRET {} ; pl_hover 700 -100 ; pl_key 73 1 ; update" \
            typed-symbol-sel-esc  bench 0 0 3 "V1 clicked, `xschem place_symbol colib/blk.sym` typed in the Command window (a start with a line of its own), Escape" "pl_click 0 0 ; typed2303 {xschem place_symbol colib/blk.sym} ; pl_hover 640 -260 ; pl_key 65307 ; update" \
            typed-iform-cell-sel-formesc bench 1 1 3 "V1 clicked, `xschem create_instance {colib blk symbol}` typed in the Command window (the form's line is written first, then its symbol is in hand), the form's own Escape at once" "pl_click 0 0 ; typed2303 {xschem create_instance {colib blk symbol}} ; update ; ciform::escape ; update" \
            menu-paste-sel-esc    bench 0 0 5 "RD clicked, Ctrl-c, V1 clicked, Edit > Paste picked in the menu (a start with a line of its own), Escape" "pl_click 350 0 ; pl_key 99 4 ; pl_click 0 0 ; pick2303 edit Paste ; pl_hover 640 -260 ; pl_key 65307 ; update" \
            t-sel-formcancel-click-RD bench 0 1 3 "V1 clicked, `t`, the text form closed with nothing typed, then a click on RD: the line of the start stands before that click's" "pl_click 0 0 ; set ::TXTSEQ {{}} ; pl_hover 620 -280 ; pl_key 116 ; update ; pl_click 350 0" \
            lform-sel-label-esc   bench 1 1 2 "V1 clicked, the key `l` (the form Add Wire Label; the key writes no opening line: issue 2374), a name typed there (the label comes in hand), Escape on the sheet" "pl_click 0 0 ; pl_hover 620 -280 ; pl_key 108 ; update ; set ::addlabel::name {NETA} ; addlabel::start_pass ; update ; pl_hover 640 -260 ; addlabel::canvas_escape ; update" \
            lform-sel-label-click-esc bench 1 1 2 "V1 clicked, the key `l`, a name typed, a click on an empty place (the label stays in hand there), Escape on the sheet" "pl_click 0 0 ; pl_hover 620 -280 ; pl_key 108 ; update ; set ::addlabel::name {NETA} ; addlabel::start_pass ; update ; pl_hover 640 -260 ; pl_click 640 -260 ; catch {addlabel::after_drop 1} ; update ; addlabel::canvas_escape ; update" \
            lform-sel-label-put-on-wire bench 1 0 2 "V1 clicked, the key `l`, a name typed, the label put down on a wire (the put-down's line says it: no line of the start)" "pl_click 0 0 ; pl_hover 620 -280 ; pl_key 108 ; update ; set ::addlabel::name {NETA} ; addlabel::start_pass ; update ; pl_hover {*}\[wiremid2303\] ; pl_click {*}\[wiremid2303\] ; update ; addlabel::canvas_escape ; update" \
            lform-sel-noname-close bench 1 0 1 "V1 clicked, the key `l`, the form closed with no name typed (nothing is let go, no line)" "pl_click 0 0 ; pl_hover 620 -280 ; pl_key 108 ; update ; addlabel::escape ; update" \
        ]
        # the toolbar's Insert Text button gives `xschem place_text` bare: no door writes a line for it
        if {$::GUI && [winfo exists .toolbar.bToolInsertText]} {
            lappend ROADS \
                tbar-text-sel-formcancel bench 0 1 2 "V1 clicked, the toolbar's Insert Text button, the text form closed with nothing typed" "pl_click 0 0 ; pl_hover 620 -280 ; set ::TXTSEQ {{}} ; .toolbar.bToolInsertText invoke ; update" \
                tbar-text-sel-esc     bench 0 1 2 "V1 clicked, the toolbar's Insert Text button, a text typed (it comes in hand), Escape on the sheet" "pl_click 0 0 ; pl_hover 620 -280 ; set ::TXTSEQ {tb2303} ; .toolbar.bToolInsertText invoke ; update ; pl_hover 660 -240 ; pl_key 65307 ; update" \
                tbar-text-sel-put     bench 0 0 2 "V1 clicked, the toolbar's Insert Text button, a text typed and put down (the put-down's line says it: no line of the start)" "pl_click 0 0 ; pl_hover 620 -280 ; set ::TXTSEQ {tb2303} ; .toolbar.bToolInsertText invoke ; update ; pl_hover 640 -260 ; pl_click 640 -260 ; update"
        } else {
            puts "skip: A2303-G-tbar-text rows, the toolbar's Insert Text button -- no toolbar here (they need a display with the toolbar shown)"
        }
        # the right button's menu (answered by a stand-in: the number context_menu gives for the
        # entry picked; 6 `Insert text`, 1 `Insert symbol`, 8 `Paste clipboard`): a pick writes
        # no line. The real menu offers these three entries only when NOTHING is selected
        # (context_menu, xschem.tcl): the roads ctx-*-sel-* give the entry's number with
        # something selected, which a person cannot do through that menu. They pin the code
        # beneath the menu (the press's arm for each number). The roads a person walks are
        # ctx-text-nosel-put and ctx-paste-nosel-put.
        if {$::GUI && [info procs context_menu] ne {}} {
            rename context_menu context_menu_2303
            proc context_menu {args} { incr ::CTXN2303 ; return $::CTX2303 }
            lappend ROADS \
                ctx-text-sel-formcancel bench 0 1 2 "V1 clicked, the number of the right button's `Insert text` given with V1 selected (the code beneath the menu), the text form closed with nothing typed" "pl_click 0 0 ; set ::TXTSEQ {{}} ; ctx2303 6 620 -280" \
                ctx-text-sel-esc      bench 0 1 2 "V1 clicked, the number of the right button's `Insert text` given with V1 selected (the code beneath the menu), a text typed (it comes in hand), Escape" "pl_click 0 0 ; ctx2303 6 620 -280 ; pl_hover 640 -260 ; pl_key 65307 ; update" \
                ctx-text-sel-put      bench 0 0 2 "V1 clicked, the number of the right button's `Insert text` given with V1 selected (the code beneath the menu), a text typed and put down (the put-down's line says it: no line of the start)" "pl_click 0 0 ; ctx2303 6 620 -280 ; pl_hover 640 -260 ; pl_click 640 -260 ; update" \
                ctx-symbol-sel-esc    bench 0 1 2 "V1 clicked, the number of the right button's `Insert symbol` given with V1 selected (the code beneath the menu), Escape" "pl_click 0 0 ; ctx2303 1 620 -280 ; pl_hover 640 -260 ; pl_key 65307 ; update" \
                ctx-symbol-sel-put    bench 0 0 2 "V1 clicked, the number of the right button's `Insert symbol` given with V1 selected (the code beneath the menu), the symbol put down (no line of the start)" "pl_click 0 0 ; ctx2303 1 620 -280 ; pl_hover 640 -260 ; pl_click 640 -260 ; update" \
                ctx-paste-sel-esc     bench 0 1 4 "RD clicked, Ctrl-c, V1 clicked, the number of the right button's `Paste clipboard` given with V1 selected (the code beneath the menu), Escape" "pl_click 350 0 ; pl_key 99 4 ; pl_click 0 0 ; ctx2303 8 620 -280 ; pl_hover 640 -260 ; pl_key 65307 ; update" \
                ctx-paste-sel-put     bench 0 0 4 "RD clicked, Ctrl-c, V1 clicked, the number of the right button's `Paste clipboard` given with V1 selected (the code beneath the menu), the copy put down (the paste's line says it: no line of the start)" "pl_click 350 0 ; pl_key 99 4 ; pl_click 0 0 ; ctx2303 8 620 -280 ; pl_hover 640 -260 ; pl_click 640 -260 ; update" \
                ctx-text-nosel-put    bench 0 0 1 "nothing selected, the right button's menu, `Insert text`, a text typed and put down (the road a person walks)" "ctx2303 6 620 -280 ; pl_hover 640 -260 ; pl_click 640 -260 ; update" \
                ctx-paste-nosel-put   bench 0 0 4 "RD clicked, Ctrl-c, a click on an empty place (nothing is selected), the right button's menu, `Paste clipboard`, the copy put down (the road a person walks)" "pl_click 350 0 ; pl_key 99 4 ; pl_click 900 -300 ; ctx2303 8 620 -280 ; pl_hover 640 -260 ; pl_click 640 -260 ; update"
        } else {
            puts "skip: A2303-G-ctx rows, the right button's menu -- no context menu here (they need a display)"
        }
        # the Insert key; and the two `-place` commands given bare, as a key bound to one or a
        # script gives them (their forms are the roads sympin-* and lform-* above)
        lappend ROADS \
            insert-sel-esc        bench 0 1 2 "V1 clicked, the Insert key, Escape" "pl_click 0 0 ; pl_hover 620 -280 ; pl_key 65379 ; update ; pl_hover 640 -260 ; pl_key 65307 ; update" \
            insert-sel-put        bench 0 0 2 "V1 clicked, the Insert key, the symbol put down (no line of the start)" "pl_click 0 0 ; pl_hover 620 -280 ; pl_key 65379 ; update ; pl_hover 640 -260 ; pl_click 640 -260 ; update" \
            insert-sel-dialogcancel bench 0 0 1 "V1 clicked, the Insert key, the file dialog cancelled (V1 stays selected)" "pl_click 0 0 ; set ::SYMRET {} ; pl_hover 620 -280 ; pl_key 65379 ; update" \
            sympin-cmd-sel-esc    pins 0 1 2 "a symbol sheet, pin A clicked, `xschem add_symbol_pin -place` given bare (no door's line), Escape" "pl_click -40 0 ; set ::pin_new_name P9 ; set ::pin_new_dir in ; pl_hover 620 -280 ; xschem add_symbol_pin -place ; update ; pl_hover 640 -260 ; pl_key 65307 ; update" \
            label-cmd-sel-esc     bench 0 1 2 "V1 clicked, `xschem add_wire_label -place` given bare with a name set (no door's line), Escape" "pl_click 0 0 ; set ::label_new_name NETA ; pl_hover 620 -280 ; xschem add_wire_label -place ; update ; pl_hover 640 -260 ; pl_key 65307 ; update"
        foreach {name sheet disp nstart nlines what steps} $ROADS {
            foreach persist {1 0} {
                check "G-$name-p$persist (persistent_command $persist; $what): the session's lines given again in a fresh xschem[expr {$disp ? { with a display} : {}}] end as the session did, the Delete key after them takes what it takes in the session, and of the $nlines line(s) the session wrote `xschem unselect_all 1 start` is $nstart" \
                    [road2303 $name $persist $sheet $disp $steps] [list 1 1 1 $nstart $nlines]
            }
        }
        if {[info procs context_menu_2303] ne {}} {
            rename context_menu {} ; rename context_menu_2303 context_menu
            set nctx 0 ; foreach {name sheet disp nstart nlines what steps} $ROADS { if {[string match ctx-* $name]} { incr nctx 2 } }
            check "G-ctx-menu-came every road of the right button's menu went through the menu: it was asked once for each road, with `persistent_command` on and off, and that is more than none" \
                [list [expr {$::CTXN2303 == $nctx}] [expr {$nctx > 0}]] {1 1}
        }
        # Tools > `Insert text` with V1 selected: the entry's command marks its start and lets V1
        # go, then its form waits with no grab. The pointer moved over the sheet meanwhile is an
        # event of the drawing area, which ends the door's command: the start's line is written.
        # Issue 2373: the entry whose form was left writes the comment of a door that did
        # nothing where its own command stood, so the start's line is written before it also
        # with the pointer at rest (a comment lets nothing go when it is given again).
        # (The fresh xschem answers the text form as the session did: closed with nothing typed.)
        if {$::GUI && [winfo exists .menubar.tools] && ![catch {.menubar.tools index {Insert text}}]} {
            set FORMCANCEL {if {[info procs enter_text_2303] eq {}} { proc enter_text {args} { set ::tctx::retval {} ; set ::props {} ; return } }}
            foreach persist {1 0} {
                set got [road2303 menu-text-sel-moved-formcancel $persist bench 1 "pl_click 0 0 ; pl_hover 620 -280 ; set ::TXTSEQ {{}} ; set ::MOVE2303 {640 -260} ; pick2303 tools {Insert text} ; update" $FORMCANCEL]
                check "G-menu-text-sel-moved-formcancel-p$persist (persistent_command $persist; V1 clicked, Tools > `Insert text`, the pointer moved over the sheet while the form `Enter text` waits, the form closed with nothing typed): the file holds `xschem unselect_all 1 start` and then the comment of the entry whose form was left, and the three lines given again in a fresh xschem with a display end as the session did, the Delete key after them takes what it takes in the session" \
                    [list $got [lrange $::ROADLINES2303 end-1 end]] [list {1 1 1 1 3} [list $START2303 {# declined: xschem place_text}]]
                set got [road2303 menu-text-sel-formcancel $persist bench 1 "pl_click 0 0 ; pl_hover 620 -280 ; set ::TXTSEQ {{}} ; pick2303 tools {Insert text} ; update" $FORMCANCEL]
                check "G-menu-text-sel-formcancel-p$persist (persistent_command $persist; the same with the pointer at rest while the form waits): the entry leaves its comment, which takes no mark off, so the file holds `xschem unselect_all 1 start` before it here too, and the three lines given again end as the session did" \
                    [list $got [lrange $::ROADLINES2303 end-1 end]] [list {1 1 1 1 3} [list $START2303 {# declined: xschem place_text}]]
            }
        } else {
            puts "skip: A2303-G-menu-text rows, Tools > `Insert text` with the pointer moved while its form waits -- no menu bar here (they need a display)"
        }
        # the next gesture after a text, a symbol or a net label put down by its key (nothing selected before)
        set PUT(text)   $T1
        set PUT(symbol) $S1
        set PUT(label)  {pl_hover 620 -280 ; pl_key 76 9 ; pl_hover 640 -260 ; pl_click 640 -260 ; update}
        set NEXT {
            none          0 1 {nothing more} {}
            w-wire-esc    0 2 {`w`, a wire drawn, Escape twice} {pl_hover 700 -100 ; pl_key 119 ; pl_click 700 -100 ; pl_hover 800 -100 ; pl_click 800 -100 ; pl_key 65307 ; pl_key 65307}
            w-esc         0 1 {`w`, Escape twice} {pl_hover 700 -100 ; pl_key 119 ; pl_hover 720 -100 ; pl_key 65307 ; pl_key 65307}
            l-line-esc    0 2 {`l` (the form Add Wire Label comes; the key writes no opening line: issue 2374), two clicks, Escape twice} {pl_hover 700 -100 ; pl_key 108 ; pl_click 700 -100 ; pl_hover 800 -100 ; pl_click 800 -100 ; pl_key 65307 ; pl_key 65307}
            r-rect-esc    0 2 {`r`, a rectangle drawn, Escape twice} {pl_hover 700 -100 ; pl_key 114 ; pl_click 700 -100 ; pl_hover 800 -40 ; pl_click 800 -40 ; pl_key 65307 ; pl_key 65307}
            click-empty   0 2 {a click on the empty sheet} {pl_click 900 -500}
            band-empty    0 2 {a rectangle dragged over the empty sheet} {pl_drag 900 -560 1000 -480}
            zoom-f        0 2 {the key `f`} {pl_key 102}
            esc           0 1 {Escape} {pl_hover 700 -100 ; pl_key 65307}
            m-esc         0 1 {`m`, Escape} {pl_hover 640 -260 ; pl_key 109 ; pl_hover 700 -200 ; pl_key 65307}
            c-esc         0 1 {`c`, Escape} {pl_hover 640 -260 ; pl_key 99 ; pl_hover 700 -200 ; pl_key 65307}
            t-again-esc   1 2 {`t`, Escape} {pl_hover 700 -100 ; pl_key 116 ; pl_hover 720 -100 ; pl_key 65307}
            I-again-esc   1 2 {Shift-I, Escape} {pl_hover 700 -100 ; pl_key 73 1 ; pl_hover 720 -100 ; pl_key 65307}
            u-U           0 3 {`u`, `U`} {pl_key 117 ; pl_key 85 1}
            shift-click-V1 0 2 {Shift and a click on V1} {pl_click 0 0 1}
            click-V1      0 2 {a click on V1} {pl_click 0 0}
            del-u         0 3 {the Delete key, `u`} {pl_hover 640 -260 ; pl_key 65535 ; pl_key 117}
            ctrl-c-ctrl-v-esc 1 3 {Ctrl-c, Ctrl-v, Escape} {pl_key 99 4 ; pl_hover 700 -100 ; pl_key 118 4 ; pl_hover 720 -100 ; pl_key 65307}
        }
        foreach thing {text symbol label} {
            foreach {nm nstart nlines what next} $NEXT {
                foreach persist {1 0} {
                    check "G-$thing-then-$nm-p$persist (persistent_command $persist; a $thing put down by its key, then $what): the session's lines given again in a fresh xschem end as the session did, the Delete key after them takes what it takes in the session, and of the $nlines line(s) the session wrote `xschem unselect_all 1 start` is $nstart" \
                        [road2303 $thing-then-$nm $persist bench 0 "$PUT($thing) ; $next ; update"] [list 1 1 1 $nstart $nlines]
                }
            }
        }
    }
}

# ── a second tab, a second window; `u` right after a replayed put-down ────────────────────
# every tab or window: its sheet's file name, what it holds and what is selected in it
set XT2303 {
proc alltabs2303 {} {
    set cur [xschem get current_win_path] ; set o {}
    foreach w {.drw .x1.drw .x2.drw} {
        if {[catch {xschem new_schematic switch $w {} 0} r] || [xschem get current_win_path] ne $w} continue
        set st [pl_state]
        lappend o [list $w [file tail [xschem get schname]] [llength [dict get $st devs]] [dict get $st texts] [dict get $st sel] [dict get $st inhand]]
    }
    catch {xschem new_schematic switch $cur {} 0}
    return [list front [xschem get current_win_path] $o]
}
proc tabsclean2303 {} {
    foreach w {.x1.drw .x2.drw .drw} { catch { xschem new_schematic switch $w {} 0 ; if {[xschem get current_win_path] eq $w} { xschem abort_operation ; xschem set_modify 0 } } }
}
proc wkey2303 {k {st 0}} { lassign $::PL_LAST mx my ; xschem callback [xschem get current_win_path] 2 $mx $my $k 0 0 $st ; update idletasks }
proc whover2303 {x y} { lassign [pl_scr $x $y] sx sy ; set ::PL_LAST [list $sx $sy] ; xschem callback [xschem get current_win_path] 6 $sx $sy 0 0 0 0 }
proc wclick2303 {x y {st 0}} {
    set w [xschem get current_win_path] ; lassign [pl_scr $x $y] sx sy ; set ::PL_LAST [list $sx $sy]
    xschem callback $w 6 $sx $sy 0 0 0 $st ; xschem callback $w 4 $sx $sy 0 1 0 $st ; xschem callback $w 5 $sx $sy 0 1 0 [expr {$st | 256}] ; update idletasks
}
}
uplevel #0 $XT2303
proc closetabs2303 {} {
    catch {xschem new_schematic switch .drw {} 0}
    foreach w {.x1.drw .x2.drw} { catch { xschem new_schematic switch $w {} 0 ; if {[xschem get current_win_path] eq $w} { xschem abort_operation ; xschem set_modify 0 ; xschem new_schematic destroy $w {} 0 } } }
    catch {xschem new_schematic switch .drw {} 0} ; update
}
# the session in tabs or windows, then its lines in a fresh xschem with a display: {ran and
# clean, every tab ends as in the session, after the Delete key in the one in front too, the
# session's lines, every tab at the session's end, every tab at the fresh xschem's end, the
# same two after the Delete key}.
# whole 0: the row reads the two ends itself (two separate windows: the pointer's crossing
# writes no line, so the whole of a replay is not the session's there, before this issue too)
proc tabs2303 {steps {whole 1}} {
    closetabs2303
    set ::TB $::TB_BENCH ; set ::TXTSEQ {}
    begin $::U2303
    xschem log_action {# end of the steps} ; set n0 [logsize]
    uplevel #0 $steps ; update idletasks
    xschem log_action {# end of the steps}
    set lines [loggained $n0]
    set sess [alltabs2303]
    whover2303 640 -260 ; wkey2303 65535 ; update idletasks
    set sessd [alltabs2303]
    tabsclean2303 ; closetabs2303
    set ::FRESHDISP2303 1
    set pre "$::U2303 ; $::XT2303 ; proc tk_messageBox {args} { return ok } ; proc alert_ {args} { return 1 } ; proc ask_save {args} { return yes }"
    lassign [pl_fresh $lines $pre [list {puts "TABS2303 [alltabs2303]"} {whover2303 640 -260 ; wkey2303 65535 ; update idletasks ; puts "TABS2303 [alltabs2303]"} {tabsclean2303}]] ran clean
    set ::FRESHDISP2303 0
    lassign $::tabs2303 tabs tabsd
    if {$whole && ($tabs ne $sess || $tabsd ne $sessd)} { puts "FAIL-why: A2303-X lines {[nopick $lines]} ; session {$sess} ; fresh {$tabs} ; after Delete: session {$sessd} ; fresh {$tabsd}" }
    list [expr {$ran && $clean == 1}] [expr {$tabs eq $sess}] [expr {$tabsd eq $sessd}] $lines $sess $tabs $sessd $tabsd
}
# of one answer of alltabs2303: what window `w` holds (`what`: 3 its texts, 4 its selection)
proc win2303 {tabs w what} { foreach t [lindex $tabs 2] { if {[lindex $t 0] eq $w} { return [lindex $t $what] } } ; return {no such window} }
# the pointer crosses into window `w` (the EnterNotify the window gets, which writes no line) and moves there
proc wenter2303 {w x y} { xschem callback $w 7 0 0 0 0 0 0 ; update idletasks ; whover2303 $x $y }
# a child xschem with a session log of its own and two windows, which ends by `exit`: the live
# lines of its log (and, asked for, the words of the texts selected in the second window at its end)
proc end2303 {tag steps {x1sel 0}} {
    set d [file join $::scratch end2303_$tag] ; file mkdir $d
    set sc [file join $d end.tcl]
    wfile $sc "set ::autosave_backup 0 ; set ::no_recent_files 1\nxschem load [list $::TB_BENCH]\nxschem zoom_full\nproc enter_text {args} { set ::tctx::retval {} ; set ::props {} ; return }\nproc tk_messageBox {args} { return ok }\nproc alert_ {args} { return 1 }\nproc ask_save {args} { return no }\nxschem select instance 0 ; update idletasks\n.tabs.add invoke ; update ; tab_ctx_cmd .tabs.x1 detach ; update\n$steps\nupdate idletasks\nputs \"END2303 front \[xschem get current_win_path\]\"\n[expr {$x1sel ? $::X1SEL2303 : {}}]\nxschem set_modify 0\nexit 0\n"
    set rc [catch {exec timeout 150 [info nameofexecutable] --pipe -q --logdir $d --script $sc > [file join $d out.txt] 2>@1} err]
    set out {} ; catch { set fd [open [file join $d out.txt]] ; set out [read $fd] ; close $fd }
    set endlines {}
    foreach lf [glob -nocomplain -directory $d Xschem.log*] {
        set fd [open $lf] ; foreach l [split [read $fd] \n] { if {[string trim $l] ne {} && ![string match {#*} $l]} { lappend endlines $l } } ; close $fd
    }
    set front {} ; regexp {END2303 front (\S+)} $out -> front
    set x1 {not read} ; regexp -line {^END2303 x1sel (.*)$} $out -> x1
    if {$rc} { puts "FAIL-why: A2303-X end2303 $tag: the child xschem ended with {[string range $err 0 200]}" }
    list $rc $front $endlines $x1
}
set X1SEL2303 {set c_ [xschem get current_win_path] ; catch {xschem new_schematic switch .x1.drw {} 0} ; set s_ {} ; foreach r_ [xschem selection] { if {[lindex $r_ 0] eq {text}} { lappend s_ [xschem getprop text [lindex $r_ 1] txt_ptr] } } ; puts "END2303 x1sel $s_" ; catch {xschem new_schematic switch $c_ {} 0}}
# one sheet and the Waveforms window of the wave suites' fixture (no simulator): the steps,
# their lines, then the viewer closed and the sheet read at the end and after the Delete key
# with the pointer on V1, in the session and in a fresh xschem: {ran and clean, the lines, the
# session's two ends, the fresh xschem's two ends} (each end as alltabs2303 gives it)
proc wave2303 {steps} {
    closetabs2303
    set ::TB $::TB_BENCH ; set ::TXTSEQ {} ; set ::WK2303 {} ; set ::WSEEN2303 {}
    begin $::U2303
    xschem log_action {# end of the steps} ; set n0 [logsize]
    uplevel #0 $steps ; update idletasks
    xschem log_action {# end of the steps}
    set lines [loggained $n0]
    if {$::WK2303 ne {}} { ms_done $::WK2303 ; update }
    xschem callback .drw 7 0 0 0 0 0 0 ; update idletasks
    set sess [alltabs2303]
    whover2303 0 0 ; wkey2303 65535 ; update idletasks
    set sessd [alltabs2303]
    tabsclean2303 ; closetabs2303
    set ::FRESHDISP2303 1
    set pre "$::U2303 ; $::XT2303 ; proc tk_messageBox {args} { return ok } ; proc alert_ {args} { return 1 } ; proc ask_save {args} { return yes }"
    lassign [pl_fresh $lines $pre [list {puts "TABS2303 [alltabs2303]"} {whover2303 0 0 ; wkey2303 65535 ; update idletasks ; puts "TABS2303 [alltabs2303]"} {tabsclean2303}]] ran clean
    set ::FRESHDISP2303 0
    lassign $::tabs2303 tabs tabsd
    list [expr {$ran && $clean == 1}] $lines $sess $sessd $tabs $tabsd
}
# The Waveforms window of rows X12 and X13 is the wave suites' fixture viewer (no simulator).
# Its library sets counters and row helpers of its own: this suite's are put back.
if {[logfile] ne {} && $GUI} {
    set keep2303 [list $fail $npass $GUI]
    foreach p_ {check group bgerror} { if {[info procs $p_] ne {}} { rename $p_ keep2303_$p_ } }
    source [file join [file dirname $PL_SUITE] wave_xy_lib.tcl]
    foreach p_ {check group bgerror} { catch {rename $p_ {}} ; if {[info procs keep2303_$p_] ne {}} { rename keep2303_$p_ $p_ } }
    lassign $keep2303 fail npass GUI
}
set ::WN2303 0
group X {
    if {[logfile] eq {} || !$GUI || ![winfo exists .tabs.add]} {
        puts "skip: A2303-X rows, a second tab and a second window, `u` after a replayed put-down -- they need the session log and a display with the tab bar (--logdir, and the display lane of the full regression)"
    } else {
        set WT {whover2303 620 -280 ; wkey2303 116 ; whover2303 640 -260 ; wclick2303 640 -260 ; update}
        set r [tabs2303 "wclick2303 0 0 ; .tabs.add invoke ; update ; $WT"]
        check "X1 V1 clicked in the first tab, the `+` of the tab bar, a text put down by `t` in the second tab: in a fresh xschem the first tab still has V1 selected and the second the text, and the Delete key in the second takes the text, as in the session" \
            [lrange $r 0 2] {1 1 1}
        set r [tabs2303 "wclick2303 0 0 ; set ::TXTSEQ {{}} ; whover2303 620 -280 ; wkey2303 116 ; update ; .tabs.add invoke ; update ; $WT"]
        check "X2 V1 clicked in the first tab, `t` there and the text form closed with nothing typed (V1 is let go), the `+` of the tab bar, a text put down in the second tab: the line `xschem unselect_all 1 start` stands before the line that makes the tab, once, and in a fresh xschem the first tab has nothing selected, as in the session" \
            [list [lrange $r 0 2] [nstart2303 [lindex $r 3]] [expr {[lsearch -exact [lindex $r 3] $START2303] < [lsearch -glob [lindex $r 3] {xschem new_schematic create*}]}]] \
            [list {1 1 1} 1 1]
        set r [tabs2303 "wclick2303 0 0 ; .tabs.add invoke ; update ; tab_ctx_cmd .tabs.x1 detach ; update ; $WT"]
        check "X3 V1 clicked, a second tab made and taken out by `Detach to window`, a text put down by `t` in that window: in a fresh xschem the first window still has V1 selected and the second the text, and the Delete key there takes the text, as in the session" \
            [lrange $r 0 2] {1 1 1}
        # two separate windows. The pointer's crossing between them writes no line, so a log
        # cannot say in which of the two a replay reads the line of a start: with a second
        # separate window open no such line is written; with it closed again the line is back
        set DET {.tabs.add invoke ; update ; tab_ctx_cmd .tabs.x1 detach ; update ; wenter2303 .x1.drw 620 -280}
        set TC {set ::TXTSEQ {{}} ; whover2303 700 -100 ; wkey2303 116 ; update}
        set r [tabs2303 "wclick2303 0 0 ; $DET ; $WT ; wclick2303 900 -500 ; wclick2303 655 -250 ; wenter2303 .drw 100 100 ; $TC ; wenter2303 .x1.drw 655 -250 ; wkey2303 65535" 0]
        set got [list [lindex $r 0] [nstart2303 [lindex $r 3]] [win2303 [lindex $r 4] .x1.drw 3] [win2303 [lindex $r 5] .x1.drw 3]]
        if {$got ne {1 0 {} {}}} { puts "FAIL-why: A2303-X5 lines {[nopick [lindex $r 3]]} ; session {[lindex $r 4]} ; fresh {[lindex $r 5]}" }
        check "X5 V1 clicked in the first window; a second tab taken out by `Detach to window`, a text put down there by `t`, a click on an empty place, a click on the text; the pointer back in the first window, `t` and its form closed with nothing typed (V1 is let go); the pointer in the second window again, the Delete key (the text goes): the log has no `xschem unselect_all 1 start` (given again it would let the second window's text go), and in a fresh xschem the text is deleted as in the session" \
            $got {1 0 {} {}}
        set r [tabs2303 "wclick2303 0 0 ; $DET ; $WT ; $TC ; wenter2303 .drw 100 100 ; $TC" 0]
        set got [list [lindex $r 0] [nstart2303 [lindex $r 3]] [llength [win2303 [lindex $r 4] .x1.drw 4]] [llength [win2303 [lindex $r 5] .x1.drw 4]]]
        if {$got ne {1 0 0 1}} { puts "FAIL-why: A2303-X6 lines {[nopick [lindex $r 3]]} ; session {[lindex $r 4]} ; fresh {[lindex $r 5]}" }
        check "X6 V1 clicked in the first window; a text put down in the second window and `t` cancelled there (the text is let go); the pointer in the first window, `t` cancelled there (V1 is let go), no line between the two: neither start has a line (a second separate window is open), and in a fresh xschem the second window's text is still selected, as before this issue" \
            $got {1 0 0 1}
        set r [tabs2303 "$DET ; $WT ; wenter2303 .drw 100 100 ; wclick2303 0 0 ; $TC ; wclick2303 350 0" 0]
        set ls [lindex $r 3]
        check "X7 a second window open, the start's own window wrote the last line and writes the next: a text put down in the second window; the pointer in the first window, V1 clicked there, `t` cancelled there, RD clicked there: no `xschem unselect_all 1 start` is written (the two clicks' lines follow each other, as before this issue)" \
            [list [nstart2303 $ls] [string match {xschem select_at *} [lindex $ls end-1]] [string match {xschem select_at *} [lindex $ls end]]] [list 0 1 1]
        # a line of the first window that selects nothing (the key `y`) before the start and after it
        set KY {whover2303 100 100 ; wkey2303 121 ; update}
        set r [tabs2303 "wclick2303 0 0 ; $DET ; $WT ; wclick2303 900 -500 ; wclick2303 655 -250 ; wenter2303 .drw 100 100 ; $KY ; $TC ; $KY ; wenter2303 .x1.drw 655 -250 ; wkey2303 65535" 0]
        set ls [lindex $r 3]
        set got [list [lindex $r 0] [nstart2303 $ls] [llength [lsearch -all -glob $ls {xschem set enable_stretch *}]] [win2303 [lindex $r 4] .x1.drw 3] [win2303 [lindex $r 5] .x1.drw 3]]
        if {$got ne {1 0 2 {} {}}} { puts "FAIL-why: A2303-X10 lines {[nopick $ls]} ; session {[lindex $r 4]} ; fresh {[lindex $r 5]}" }
        check "X10 V1 clicked in the first window; a text put down in the second window, a click on an empty place, a click on the text; the pointer back in the first window, the key `y` (its line selects nothing), `t` and its form closed with nothing typed (V1 is let go), `y` again; the pointer in the second window, the Delete key (the text goes): the log has both lines of `y` and no `xschem unselect_all 1 start`, and in a fresh xschem the text is deleted as in the session" \
            $got {1 0 2 {} {}}
        # the second window closed by its corner: one window again, the line is written
        set CLOSEB {xschem set_modify 0 ; uplevel #0 [wm protocol [winfo toplevel [xschem get current_win_path]] WM_DELETE_WINDOW] ; update}
        set r [tabs2303 "wclick2303 0 0 ; $DET ; $WT ; $CLOSEB ; wenter2303 .drw 100 100 ; $TC ; wclick2303 350 0"]
        set ls [lindex $r 3]
        check "X11 the control of X5 to X10: V1 clicked, a text put down in a second window, that window closed by its corner; `t` cancelled in the first window (V1 is let go), RD clicked: `xschem unselect_all 1 start` is written once, after the line that closes the window and before the click's, and a fresh xschem ends as the session, after the Delete key too" \
            [list [lrange $r 0 2] [nstart2303 $ls] [string match {xschem new_schematic destroy *} [lindex $ls end-2]] [lindex $ls end-1] [string match {xschem select_at *} [lindex $ls end]]] [list {1 1 1} 1 1 $START2303 1]
        closetabs2303
        # xschem ends with two separate windows open: no line of a start is the last of the log
        set KT {xschem callback .drw 6 300 300 0 0 0 0 ; xschem callback .drw 2 300 300 116 0 0 0 ; update idletasks}
        set r [end2303 other "xschem callback .x1.drw 7 0 0 0 0 0 0 ; update idletasks\nxschem log_action {xschem get schname}\nxschem callback .drw 7 0 0 0 0 0 0 ; update idletasks\n$KT"]
        check "X8 a device selected in the first window, a second window by `Detach to window`, a live line written from the second window; the pointer back in the first window (the crossing writes no line), `t` there and its form closed with nothing typed, then xschem ends: the log does not end with `xschem unselect_all 1 start` and holds none" \
            [list [lindex $r 0] [lindex $r 1] [nstart2303 [lindex $r 2]] [lindex [lindex $r 2] end]] [list 0 .drw 0 {xschem get schname}]
        set r [end2303 own "xschem callback .drw 7 0 0 0 0 0 0 ; update idletasks\nxschem log_action {xschem get schname}\n$KT\nxschem callback .x1.drw 7 0 0 0 0 0 0 ; update idletasks"]
        check "X9 the same with the last live line written from the first window: the pointer in the first window, the live line written from there, `t` cancelled there, the pointer in the second window when xschem ends: with the second window open the log holds no `xschem unselect_all 1 start` and ends with the live line" \
            [list [lindex $r 0] [lindex $r 1] [nstart2303 [lindex $r 2]] [lindex [lindex $r 2] end]] [list 0 .x1.drw 0 {xschem get schname}]
        # a text put down in the second window (it stays selected), a line of the first window that selects nothing, its start given up, the end
        set EPUT "proc enter_text {args} { set ::tctx::retval hello2303 ; set ::props {} ; return }\nxschem callback .x1.drw 7 0 0 0 0 0 0 ; update idletasks\nxschem callback .x1.drw 6 400 300 0 0 0 0 ; xschem callback .x1.drw 2 400 300 116 0 0 0 ; update ; xschem callback .x1.drw 6 420 320 0 0 0 0 ; xschem callback .x1.drw 4 420 320 0 1 0 0 ; xschem callback .x1.drw 5 420 320 0 1 0 256 ; update idletasks\nproc enter_text {args} { set ::tctx::retval {} ; set ::props {} ; return }"
        set r [end2303 ytext "$EPUT\nxschem callback .drw 7 0 0 0 0 0 0 ; update idletasks\nxschem callback .drw 6 300 300 0 0 0 0 ; xschem callback .drw 2 300 300 121 0 0 0 ; update idletasks\n$KT" 1]
        set ::FRESHDISP2303 1 ; set ::tabs2303 {}
        pl_fresh [lindex $r 2] "$::U2303 ; $::XT2303 ; proc tk_messageBox {args} { return ok } ; proc alert_ {args} { return 1 } ; proc ask_save {args} { return yes }" [list {puts "TABS2303 [alltabs2303]"} {tabsclean2303}]
        set ::FRESHDISP2303 0
        set got [list [lindex $r 0] [nstart2303 [lindex $r 2]] [lindex [lindex $r 2] end] [lindex $r 3] [win2303 [lindex $::tabs2303 0] .x1.drw 4]]
        if {$got ne [list 0 0 {xschem set enable_stretch 1} hello2303 {{text hello2303}}]} { puts "FAIL-why: A2303-X14 lines {[lindex $r 2]} ; fresh {[lindex $::tabs2303 0]}" }
        check "X14 a text put down in the second window (it stays selected); the pointer back in the first window, the key `y` there (its line selects nothing), `t` and its form closed with nothing typed, then xschem ends: the log ends with the line of `y` and holds no `xschem unselect_all 1 start`, and given again in a fresh xschem the second window's text is selected, as at the session's end" \
            $got [list 0 0 {xschem set enable_stretch 1} hello2303 {{text hello2303}}]
        closetabs2303
        set ::TB $::TB_BENCH
        set r [session $U2303 "pl_click 0 0 ; pl_hover 620 -280 ; pl_key 116 ; pl_hover 640 -260 ; pl_click 640 -260" {{pl_key 117} {pl_key 85 1} {pl_hover 640 -260 ; pl_key 65535} {pl_key 117}}]
        set ok [same $r]
        if {!$ok} { puts "FAIL-why: A2303-X4: [why $r]" }
        check "X4 V1 clicked, a text put down by `t`; the lines given again here and in a fresh xschem, then `u` at once: the text is gone and nothing is selected, as in the session; `U`, the Delete key and `u` after it end as in the session too" \
            [list $ok [dict get [lindex [dict get $r more] 0] texts] [dict get [lindex [dict get $r more] 0] sel]] [list 1 {} {}]
        tidy2303
        # A Waveforms window is no schematic window. ::WSEEN2303: {the viewer's window is up, the
        # context in front is a Waveforms window} where the steps say so
        set OPENV {set ::WK2303 [ms_session w2303_[incr ::WN2303] tbms] ; ms_both $::ms_raw 1.0 ; pcall wviewer::open $::WK2303 ; ms_ready $::WK2303 ; pcall wviewer::attach_raw $::WK2303 $::ms_raw tran ; pcall wviewer::add_trace $::WK2303 0 v(a) ; update}
        set SEEN {lappend ::WSEEN2303 [list [winfo exists [wviewer::window_for $::WK2303].drw] [pcall xschem get wave_viewer]]}
        set INV {xschem callback [wviewer::window_for $::WK2303].drw 7 0 0 0 0 0 0 ; update idletasks}
        set r [wave2303 "wclick2303 0 0 ; $DET ; $WT ; $CLOSEB ; $OPENV ; wenter2303 .drw 100 100 ; $TC ; $SEEN"]
        lassign $r ok ls sess sessd tabs tabsd
        set got [list $ok [nstart2303 $ls] [lindex $ls end] $::WSEEN2303 [win2303 $sess .drw 4] [win2303 $tabs .drw 4] [expr {[win2303 $sessd .drw 2] == [win2303 $sess .drw 2]}] [expr {[win2303 $tabsd .drw 2] == [win2303 $sessd .drw 2]}]]
        if {$got ne [list 1 1 $START2303 {{1 0}} {} {} 1 1]} { puts "FAIL-why: A2303-X12 lines {[nopick $ls]} ; session {$sess} after Delete {$sessd} ; fresh {$tabs} after Delete {$tabsd}" }
        check "X12 V1 clicked; a text put down in a second window, that window closed by its corner; a Waveforms window opened (its making writes no line); the pointer back on the sheet, `t` and its form closed with nothing typed (V1 is let go): `xschem unselect_all 1 start` is the log's last line, once, and in a fresh xschem nothing is selected and the Delete key with the pointer on V1 takes no device, as in the session" \
            $got [list 1 1 $START2303 {{1 0}} {} {} 1 1]
        set r [wave2303 "wclick2303 0 0 ; $OPENV ; wenter2303 .drw 100 100 ; $TC ; $INV ; $SEEN ; pcall wviewer::add_graph \$::WK2303 ; update ; wenter2303 .drw 100 100 ; wclick2303 350 0"]
        lassign $r ok ls sess sessd tabs tabsd
        set got [list [nstart2303 $ls] [lindex $ls end-2] [string match {wviewer::add_graph *} [lindex $ls end-1]] $::WSEEN2303 [win2303 $sess .drw 4] [win2303 $tabs .drw 4] [expr {[win2303 $sessd .drw 2] == [win2303 $sess .drw 2] - 1}] [expr {[win2303 $tabsd .drw 2] == [win2303 $sessd .drw 2]}]]
        if {$got ne [list 1 $START2303 1 {{1 1}} {{inst RD}} {{inst RD}} 1 1]} { puts "FAIL-why: A2303-X13 lines {[nopick $ls]} ; session {$sess} after Delete {$sessd} ; fresh {$tabs} after Delete {$tabsd}" }
        check "X13 one sheet and its Waveforms window: V1 clicked, the Waveforms window opened; `t` cancelled on the sheet (V1 is let go); the pointer in the Waveforms window, a strip added there (the line `wviewer::add_graph` is written with the Waveforms window the context in front); the pointer back on the sheet, RD clicked: `xschem unselect_all 1 start` stands once, right before the Waveforms window's line, and in a fresh xschem RD is selected and the Delete key takes it, as in the session" \
            $got [list 1 $START2303 1 {{1 1}} {{inst RD}} {{inst RD}} 1 1]
        tidy2303
    }
}

# ── Tools > `Replay action log...` picked while a tool is armed ────────────────────────────
# One log of three lines (a click on V1, a text and a symbol put down, each with the word),
# given by the menu's entry in an xschem that has just done what the row says (the file
# chooser and the door's question are answered by stand-ins). Answers {the tool's bits before
# the door, after it, how often the door asked, what is selected at the end, then Escape
# twice and the Delete key with the pointer on the symbol: is R77 on the sheet, is V1, the
# texts}.
proc door2303 {persist arm how {lf {}}} {
    if {$lf eq {}} { set lf $::LF2303 }
    set ::LFNOW2303 $lf
    bench2303 ; set ::persistent_command $persist
    uplevel #0 $arm ; update idletasks
    set ui0 [expr {[xschem get ui_state] & ~8}]
    set ::ASKED2303 0
    switch -- $how {
        menu   { pick2303 tools {Replay action log...} }
        typed  { typed2303 "replay_action_log_run [list $lf]" }
        script { replay_action_log_run $lf }
    }
    update idletasks
    set ui1 [expr {[xschem get ui_state] & ~8}] ; set sel [sel2303]
    esc ; esc
    pl_hover 760 -260 ; pl_key 65535 ; update idletasks
    set got [list $ui0 $ui1 $::ASKED2303 $sel [expr {[pl_idx R77] >= 0}] [expr {[pl_idx V1] >= 0}] [dict get [pl_state] texts]]
    tidy2303
    return $got
}
group R {
    # the command the door calls, given by hand (every arm)
    bench2303
    xschem select instance [pl_idx RD] ; update idletasks
    pl_hover 900 -100 ; pl_key 119 ; update idletasks
    set u0 [expr {[xschem get ui_state] & ~8}]
    set rc1 [catch {xschem escape_armed_tool} r1] ; set u1 [expr {[xschem get ui_state] & ~8}] ; set s1 [sel2303]
    set rc2 [catch {xschem escape_armed_tool} r2]
    check "R-cmd-wire RD selected, `w` (the wire tool waits for its first click); `xschem escape_armed_tool`: it answers 1, the tool is given up, RD is still selected; given again it answers 0" \
        [list [expr {$u0 != 0}] $rc1 $r1 $u1 $s1 $rc2 $r2] [list 1 0 1 0 {{inst RD}} 0 0]
    tidy2303
    bench2303
    copy_paste
    set u0 [expr {[xschem get ui_state] & ~8}] ; set n0 [xschem get instances]
    set rc1 [catch {xschem escape_armed_tool} r1] ; set u1 [expr {[xschem get ui_state] & ~8}]
    check "R-cmd-hand a paste on the pointer; `xschem escape_armed_tool`: it answers 0, and the paste is still on the pointer" \
        [list [expr {$u0 != 0}] $rc1 $r1 [expr {$u1 == $u0}] [expr {[xschem get instances] == $n0}]] {1 0 0 1 1}
    tidy2303
    # the question the door asks first, given by hand (every arm)
    bench2303
    set q0 [xschem in_hand_or_begun]
    pl_hover 900 -100 ; pl_key 119 ; update idletasks
    set q1 [xschem in_hand_or_begun] ; set u1 [expr {[xschem get ui_state] & ~8}]
    tidy2303
    bench2303
    copy_paste
    set u0 [xschem get ui_state] ; set q2 [xschem in_hand_or_begun]
    check "R-cmd-asked `xschem in_hand_or_begun` by hand: 0 in a quiet window, 0 with the wire command waiting (which stays armed), 1 with a paste on the pointer, and it changes nothing there" \
        [list $q0 $q1 [expr {$u1 != 0}] $q2 [expr {[xschem get ui_state] == $u0}]] {0 0 1 1 1}
    tidy2303
    if {!$GUI || ![winfo exists .menubar.tools] || [catch {.menubar.tools index {Replay action log...}}]} {
        puts "skip: A2303-R rows, Tools > `Replay action log...` picked while a tool is armed -- no menu bar here (they need a display)"
    } else {
        set ::LF2303 [file join $scratch armed2303.log]
        wfile $::LF2303 "xschem select_at 0 0\nxschem text $TXT selected\nxschem instance devices/res.sym 760 -260 0 0 {name=R77 value=1k} selected\n"
        # the same without the click's line: the log of the control with a tool armed at a
        # script's call (a click's line read while something is selected takes every bit of
        # the window down, the armed tool's too)
        set ::LFP2303 [file join $scratch armedp2303.log]
        wfile $::LFP2303 "xschem text $TXT selected\nxschem instance devices/res.sym 760 -260 0 0 {name=R77 value=1k} selected\n"
        rename tk_getOpenFile tk_getOpenFile_2303 ; proc tk_getOpenFile {args} { return $::LFNOW2303 }
        rename ask_save ask_save_2303
        proc ask_save {args} {
            if {[info exists ::replay_unsaved_asking] && $::replay_unsaved_asking} { incr ::ASKED2303 ; return $::ANSWER2303 }
            return [ask_save_2303 {*}$args]
        }
        set ::ANSWER2303 yes
        set WIRE {pl_hover 900 -100 ; pl_key 119 ; pl_click 900 -100 ; pl_hover 1000 -100 ; pl_click 1000 -100 ; update}
        # the tool's bits (ui_state without the selection's): 1 a wire that waits for its next
        # click, 4 a line, 65536 a command that waits for its first click
        # name, persistent_command, the door, what the designer did, the bits before the door,
        # how often the door asks, the steps
        set ARMED [list \
            wire-rest   1 menu  "`w`, a wire drawn (the wire tool waits for the next wire)" 1 1 $WIRE \
            w-alone     1 menu  "`w` alone (nothing is unsaved: the door asks nothing)" 65536 0 {pl_hover 900 -100 ; pl_key 119 ; update} \
            wire-begun  0 menu  "`w` and one click (a wire begun)" 1 0 {pl_hover 900 -100 ; pl_key 119 ; pl_click 900 -100 ; pl_hover 960 -100 ; update} \
            wire-menu   1 menu  "Tools > `Insert wire`, a wire drawn" 1 1 {pl_hover 900 -100 ; pick2303 tools {Insert wire} ; pl_click 900 -100 ; pl_hover 1000 -100 ; pl_click 1000 -100 ; update} \
            line-begun  1 menu  "Shift-L and one click (a line begun)" 4 0 {pl_hover 900 -100 ; pl_key 76 1 ; pl_click 900 -100 ; pl_hover 960 -100 ; update} \
            m-waiting   1 menu  "`m` with nothing selected (the move waits for its click)" 65536 0 {pl_hover 900 -100 ; pl_key 109 ; update}]
        if {[winfo exists .ciw.c.e]} {
            lappend ARMED wire-rest-typed 1 typed "`w`, a wire drawn; the door typed in the Command window (`replay_action_log_run <file>`)" 1 1 $WIRE
        } else {
            puts "skip: A2303-R-wire-rest-typed, the door typed in the Command window -- no Command window here"
        }
        foreach {nm persist how what ui0 asks arm} $ARMED {
            set got [door2303 $persist $arm $how]
            if {$got ne [list $ui0 0 $asks {{inst R77}} 0 1 word2303]} { puts "FAIL-why: A2303-R-$nm got {$got}" }
            check "R-$nm (persistent_command $persist; $what; then the log given by [expr {$how eq {menu} ? {Tools > `Replay action log...`} : {the typed door}}]): the door asks $asks time(s), the tool is given up before the first line (its bits $ui0 before, none after), the replay ends with the symbol R77 alone selected, and the Delete key takes R77 and keeps V1 and the text" \
                $got [list $ui0 0 $asks {{inst R77}} 0 1 word2303]
        }
        # what the door leaves as it is: the tool stays (its bits are the same after), and the
        # put-downs' lines select nothing, as before (a thing on the pointer and a shape begun
        # at a person's door: the rows R-held-* below)
        foreach {nm persist how what arm} [list \
            none          1 menu   "nothing armed" {} \
            wire-rest-script 1 script "`w`, a wire drawn; the door's runner called by a script, not by a person" $WIRE \
        ] {
            set got [door2303 $persist $arm $how [expr {$nm eq {none} ? $::LF2303 : $::LFP2303}]]
            lassign $got ui0 ui1 asked sel has77 hasV1 texts
            set left [expr {$nm eq {none} ? ($ui0 == 0 && $sel eq {{inst R77}}) : ($ui0 != 0 && $sel ne {{inst R77}})}]
            if {!($ui1 == $ui0 && $left)} { puts "FAIL-why: A2303-R-left-$nm got {$got}" }
            check "R-left-$nm (the control; $what; then the log given by [expr {$how eq {menu} ? {Tools > `Replay action log...`} : {a script's call of the door's runner}}]): the door gives nothing up (the bits are the same after it)[expr {$nm eq {none} ? {, and the replay ends with R77 alone selected} : {, and R77 is not the selection at the end: a put-down's line read with something in hand or armed selects nothing}}]" \
                [list [expr {$ui1 == $ui0}] $left] {1 1}
        }
        # the door's question answered No: nothing is given again, and nothing is given up
        set ::ANSWER2303 no
        set got [door2303 1 $WIRE menu]
        set ::ANSWER2303 yes
        check "R-no (`w`, a wire drawn; Tools > `Replay action log...`; the door's question answered No): the door asked once, the wire tool is still armed, and nothing of the log is on the sheet" \
            [list [lindex $got 0] [lindex $got 1] [lindex $got 2] [lindex $got 4] [lindex $got 6]] {1 1 1 0 {}}
        # the session's own log of that road (the wire's line, then the door's own line with the
        # record of the file it read), given again in a fresh xschem with a display
        if {[logfile] eq {}} {
            puts "skip: A2303-R-relog, the log of a session that gave a log again with the wire tool armed -- the log is off here (--nolog); it runs with --logdir and on the display lane of the full regression"
        } else {
            set ::TB $::TB_BENCH ; set ::LFNOW2303 $::LF2303 ; set ::FRESHDISP2303 1
            set rc [catch {session $U2303 "$WIRE ; pick2303 tools {Replay action log...} ; update idletasks" {{pl_hover 760 -260 ; pl_key 65535}}} r]
            set ::FRESHDISP2303 0
            if {$rc} {
                puts "FAIL-why: A2303-R-relog RAISED $r"
                set got raised
            } else {
                lassign [parts $r] lines sess more
                lassign [dict get $r child] ran clean cend csteps
                set got [list [string match {xschem wire *} [lindex $lines 0]] [llength $lines] [string match {replay_action_log_run *} [lindex $lines end]] [dict get $sess sel] [dict get $sess inhand] \
                             [expr {$ran && $clean == 1}] [expr {$sess eq $cend}] [expr {[lindex $more 0] eq [lindex $csteps 0]}]]
                if {$got ne [list 1 2 1 {{inst R77}} 0 1 1 1]} { puts "FAIL-why: A2303-R-relog got {$got} lines {[nopick $lines]} ; session sel {[dict get $sess sel]} fresh sel {[expr {$cend eq {} ? {?} : [dict get $cend sel]}]}" }
            }
            check "R-relog (`w`, a wire drawn, Tools > `Replay action log...`; then that session's OWN log given again in a fresh xschem with a display): the session wrote two lines, the wire's and the door's own (none for the tool given up), and ends with R77 alone selected and nothing armed; the fresh xschem ends as the session did, and the Delete key after it takes what it takes in the session" \
                $got [list 1 2 1 {{inst R77}} 0 1 1 1]
            tidy2303
        }
        rename tk_getOpenFile {} ; rename tk_getOpenFile_2303 tk_getOpenFile
        rename ask_save {} ; rename ask_save_2303 ask_save
    }
}

# ── the door and everything else a window can be in the middle of ──────────────────────────
# The states a window can be in at Tools > `Replay action log...`:
#   R-wait-*   a command that only waits for its first click (the key `r`, Shift-P, Shift-C,
#              Ctrl-Shift-C, View > `Zoom box`, the two wire cuts of Tools, Shift-D, Shift-R,
#              Shift-F and Edit > `Push schematic` with nothing selected, the toolbar's
#              shape buttons) and a click mode (the net highlight pick, the unhighlight
#              pick, deselect one at a time): given up as Escape gives it up, before the
#              log's first line.
#   R-beside-* a click mode beside a tool that waits (the key `d` with the wire tool resting,
#              a wire begun or a line begun; the highlight mode with the deselect mode):
#              one press of Escape ends the mode alone, the door gives up until nothing
#              waits; the session's own log then ends the same in a fresh xschem.
#   R-held-*   a thing on the pointer, a shape begun: the door does not start, says one
#              sentence and brings the Command window forward, and everything is as it was;
#              the next click puts the thing down as ever.
#   R-quiet-*  a window with nothing under way: the log runs (the controls of the refusal).
#   R-inside-* the door's own line read while a log is being given again.
# what is stored on the sheet beside the devices: the shapes of every layer, the wires, the texts
proc shapes2303 {} {
    set o {}
    foreach k {rects lines polygons arcs} {
        set n 0
        for {set c 0} {$c < 22} {incr c} { if {![catch {xschem get $k $c} v] && [string is integer -strict $v]} { incr n $v } }
        lappend o $n
    }
    lappend o [xschem get wires] [xschem get texts]
}
# the two parts of the status line a command writes its prompt in (the first also shows where
# the pointer is, which is no prompt)
proc prompt2303 {} {
    set o {} ; set sb [xschem get top_path].statusbar
    foreach n {1 10} {
        set t {} ; if {[winfo exists $sb.$n]} { set t [string trim [$sb.$n cget -text]] }
        if {[string match {mouse = *} $t]} { set t {} }
        lappend o $t
    }
    return $o
}
# the stand-ins of the door's file chooser and of its question over unsaved work
proc doorstand2303 {on} {
    if {$on} {
        rename tk_getOpenFile tk_getOpenFile_2303 ; proc tk_getOpenFile {args} { return $::LFNOW2303 }
        rename ask_save ask_save_2303
        proc ask_save {args} {
            if {[info exists ::replay_unsaved_asking] && $::replay_unsaved_asking} { incr ::ASKED2303 ; return $::ANSWER2303 }
            return [ask_save_2303 {*}$args]
        }
        set ::ANSWER2303 yes
    } else {
        rename tk_getOpenFile {} ; rename tk_getOpenFile_2303 tk_getOpenFile
        rename ask_save {} ; rename ask_save_2303 ask_save
    }
}
# A command that waits, then the door with the log `lf`. Answers {the command's bits before the
# door (ui_state without the selection's, ui_state2), the bits of ui_state after it, what is
# selected at the end, 1 when a shape, a wire or a text was stored, then the Delete key with
# the pointer on V1: is R77 on the sheet, is V1; then `u`: is R77 on the sheet}.
proc waitdoor2303 {v1 arm lf} {
    set ::LFNOW2303 $lf
    bench2303
    if {$v1} { pl_click 0 0 ; update idletasks }
    uplevel #0 $arm ; update idletasks
    set ui0 [list [expr {[xschem get ui_state] & ~8}] [xschem get ui_state2]]
    set sh0 [shapes2303] ; set ::ASKED2303 0
    pick2303 tools {Replay action log...} ; update idletasks
    set ui1 [expr {[xschem get ui_state] & ~8}] ; set sel [sel2303]
    set stored [expr {[shapes2303] ne $sh0}]
    pl_hover 0 0 ; pl_key 65535 ; update idletasks
    set d77 [expr {[pl_idx R77] >= 0}] ; set dV1 [expr {[pl_idx V1] >= 0}]
    pl_key 117 ; update idletasks
    set got [list $ui0 $ui1 $sel $stored $d77 $dV1 [expr {[pl_idx R77] >= 0}]]
    tidy2303
    return $got
}
# The give-up by itself (the door with a log that holds a comment alone), and the Escape key in
# the same state: {the bits of ui_state after, what is selected, stored, the sheet's modified
# mark} of each. Answers {the bits before, the door's, Escape's, 1 when ui_state2 is the same
# after both, 1 when no prompt stands in the status line after the door that Escape takes away}.
proc waitalone2303 {v1 arm} {
    set o {}
    foreach how {door escape} {
        set ::LFNOW2303 $::LFC2303
        bench2303
        if {$v1} { pl_click 0 0 ; update idletasks }
        uplevel #0 $arm ; update idletasks
        set ui0 [list [expr {[xschem get ui_state] & ~8}] [xschem get ui_state2]]
        set sh0 [shapes2303]
        if {$how eq {door}} { pick2303 tools {Replay action log...} } else { pl_key 65307 }
        update idletasks
        lappend o [list [expr {[xschem get ui_state] & ~8}] [sel2303] [expr {[shapes2303] ne $sh0}] [xschem get modified]]
        set ui2($how) [xschem get ui_state2] ; set pr($how) [prompt2303]
        tidy2303
    }
    set gone 1
    foreach d $pr(door) e $pr(escape) { if {$d ne {} && $d ne $e} { set gone 0 } }
    if {!$gone} { puts "why: A2303-R-wait the status line after the door {$pr(door)} after Escape {$pr(escape)}" }
    return [list $ui0 {*}$o [expr {$ui2(door) == $ui2(escape)}] $gone]
}
# everything a refusal must leave as it was: the bits, the sheet with each device's place, the
# shapes, the selection, the modified mark, where the pointer was last, the resting command
proc heldsnap2303 {} {
    list [xschem get ui_state] [xschem get ui_state2] [pl_state] [shapes2303] [xschem get modified] \
         [xschem get mousex_snap] [xschem get mousey_snap] [xschem get last_command]
}
set ::REFUSED2303 {# replay: * was not replayed: *press Escape, then replay again.}
# 1 when toplevel `a` is above toplevel `b` in the stacking; the window manager answers late,
# so the answer is waited for, with an end
proc above2303 {a b} {
    set t0 [clock milliseconds]
    while {![wm stackorder $a isabove $b] && [clock milliseconds] - $t0 < 5000} { update ; after 50 }
    wm stackorder $a isabove $b
}
# A state, then the door (`how`: the menu's entry, the door typed in the Command window, a
# script's call of the runner). Answers {1 when a bit beside the selection's is up before, how
# often the refusal's sentence was said, how often the door asked, how many replays began, 1
# when everything is as before the door}. The state is left as it is (the caller goes on).
proc held2303 {sheet arm how lf} {
    set ::LFNOW2303 $lf
    if {$sheet eq {pins}} { pinsheet2303 } else { bench2303 }
    uplevel #0 $arm ; update idletasks
    set s0 [heldsnap2303] ; set b0 $::replay_door_began
    set ::shown2303 {} ; set ::ASKED2303 0
    switch -- $how {
        menu   { pick2303 tools {Replay action log...} }
        typed  { typed2303 "replay_action_log_run [list $lf]" }
        script { replay_action_log_run $lf }
    }
    update idletasks
    set said 0 ; foreach l $::shown2303 { if {[string match $::REFUSED2303 $l]} { incr said } }
    set s1 [heldsnap2303]
    if {$s1 ne $s0} { puts "why: A2303-R-held ($how) before {[lrange $s0 0 1] [dict get [lindex $s0 2] sel] [lrange $s0 3 end]} after {[lrange $s1 0 1] [dict get [lindex $s1 2] sel] [lrange $s1 3 end]}" }
    list [expr {([lindex $s0 0] & ~8) != 0}] $said $::ASKED2303 [expr {$::replay_door_began - $b0}] [expr {$s1 eq $s0}]
}
# A quiet window, then the door by the menu's entry. Answers {the refusal's sentences said, 1
# when the door said that the log was replayed, how many replays began, 1 when the door said
# that the replay stopped at a line}.
proc quiet2303 {arm lf} {
    set ::LFNOW2303 $lf
    bench2303
    uplevel #0 $arm ; update idletasks
    set b0 $::replay_door_began ; set ::shown2303 {} ; set ::ASKED2303 0
    pick2303 tools {Replay action log...} ; update idletasks
    set said 0 ; set done 0 ; set stopped 0
    foreach l $::shown2303 {
        if {[string match $::REFUSED2303 $l]} { incr said }
        if {[string match {# replayed action log *} $l]} { incr done }
        if {[string match {# replay STOPPED*} $l]} { incr stopped }
    }
    list $said $done [expr {$::replay_door_began - $b0}] $stopped
}
# A log whose one line is `inner`, given by a script's call of the runner in an xschem that has
# just done `arm` (V1 clicked first). Answers {the bits of ui_state before, after, what is
# selected at the end, is R77 on the sheet, what the runner answered}.
proc inside2303 {arm inner} {
    set ::LFNOW2303 $::LFB2303
    set a [file join $::scratch inside2303.log] ; wfile $a $inner
    bench2303 ; pl_click 0 0 ; update idletasks
    uplevel #0 $arm ; update idletasks
    set ui0 [expr {[xschem get ui_state] & ~8}]
    set rc [catch {replay_action_log_run $a} r] ; update idletasks
    set got [list $ui0 [expr {[xschem get ui_state] & ~8}] [sel2303] [expr {[pl_idx R77] >= 0}] [list $rc $r]]
    tidy2303
    return $got
}
group R {
    if {!$GUI || ![winfo exists .menubar.tools] || [catch {.menubar.tools index {Replay action log...}}]} {
        puts "skip: A2303-R-wait, R-held, R-quiet and R-inside rows, the door with a command that waits, a thing in hand, a quiet window, and the door's line inside a replay -- no menu bar here (they need a display)"
    } else {
        doorstand2303 1
        set R77LINE {xschem instance devices/res.sym 760 -260 0 0 {name=R77 value=1k} selected}
        # the logs: a put-down alone; a click on RD and the put-down; a comment alone
        set ::LFB2303 [file join $scratch waitb2303.log] ; wfile $::LFB2303 $R77LINE
        set LFK [file join $scratch waitk2303.log] ; wfile $LFK "xschem select_at 350 0\n$R77LINE"
        set ::LFC2303 [file join $scratch waitc2303.log] ; wfile $::LFC2303 "# a log that holds a comment alone"
        set TB2303 [expr {[winfo exists .toolbar.bToolInsertRect]}]
        # name, can V1 be selected while it is armed, its bits (ui_state, ui_state2), what the designer did, the steps
        set WAITS [list \
            rect-key     1 {65536 4}     "the key `r`"                   {pl_hover 900 -100 ; pl_key 114 ; update} \
            polygon-key  1 {65536 32}    "Shift-P"                       {pl_hover 900 -100 ; pl_key 80 1 ; update} \
            arc-key      1 {65536 64}    "Shift-C"                       {pl_hover 900 -100 ; pl_key 67 1 ; update} \
            circle-key   1 {65536 128}   "Ctrl-Shift-C"                  {pl_hover 900 -100 ; pl_key 67 5 ; update} \
            zoombox-menu 1 {65536 8}     "View > `Zoom box`"             {pl_hover 900 -100 ; pick2303 view {Zoom box} ; update} \
            wirecut-menu 1 {65536 512}   "Tools > `Break wires at mouse position, align cut point`" {pl_hover 900 -100 ; pick2303 tools {Break wires at mouse position, align cut point} ; update} \
            wirecut2-menu 1 {65536 1024} "Tools > `Break wires at mouse position`" {pl_hover 900 -100 ; pick2303 tools {Break wires at mouse position} ; update} \
            desel-key    1 {65536 4096}  "Shift-D"                       {pl_hover 900 -100 ; pl_key 68 1 ; update} \
            rotate-key   0 {65536 16384} "Shift-R with nothing selected" {pl_hover 900 -100 ; pl_key 82 1 ; update} \
            flip-key     0 {65536 16384} "Shift-F with nothing selected" {pl_hover 900 -100 ; pl_key 70 1 ; update} \
            descend-menu 0 {65536 32768} "Edit > `Push schematic` with nothing selected" {pl_hover 900 -100 ; pick2303 edit {Push schematic} ; update}]
        if {$TB2303} {
            lappend WAITS \
                rect-toolbar    1 {65536 4}   "the toolbar's Insert Rectangle" {pl_hover 900 -100 ; .toolbar.bToolInsertRect invoke ; update} \
                polygon-toolbar 1 {65536 32}  "the toolbar's Insert Polygon"   {pl_hover 900 -100 ; .toolbar.bToolInsertPolygon invoke ; update} \
                arc-toolbar     1 {65536 64}  "the toolbar's Insert Arc"       {pl_hover 900 -100 ; .toolbar.bToolInsertArc invoke ; update} \
                circle-toolbar  1 {65536 128} "the toolbar's Insert Circle"    {pl_hover 900 -100 ; .toolbar.bToolInsertCircle invoke ; update}
        } else {
            puts "skip: A2303-R-wait-*-toolbar, the toolbar's four shape buttons -- no toolbar here (they need a display with the toolbar shown)"
        }
        # the click modes hold no object either: the net highlight pick, the unhighlight pick,
        # and the mode that deselects one at a time (it is entered only with something selected)
        # and a descend that waits whose start a click mode's click has taken down: the Escape
        # key ends both there
        lappend WAITS \
            hilight-mode   0 {1048576 0} "`xschem hilight_net_interactive` with nothing selected (the click mode that highlights nets)" {pl_hover 900 -100 ; xschem hilight_net_interactive ; update} \
            unhilight-mode 0 {2097152 0} "`xschem unhilight_net_interactive` with nothing selected (the click mode that takes highlights off)" {pl_hover 900 -100 ; xschem unhilight_net_interactive ; update} \
            deselect-mode  1 {4194304 0} "`xschem deselect_mode` (the click mode that deselects one at a time)" {pl_hover 900 -100 ; xschem deselect_mode ; update} \
            descend-burned 0 {1048576 32768} "Edit > `Push schematic` with nothing selected, then `xschem hilight_net_interactive` (the key `9` of the Cadence key set), then a click on the empty sheet: the click's release takes the menu's start down while the descend still waits and the click mode is still on" {pl_hover 900 -100 ; pick2303 edit {Push schematic} ; update ; xschem hilight_net_interactive ; update ; pl_hover 900 -300 ; pl_click 900 -300 ; update}
        foreach {nm v1ok bits what arm} $WAITS {
            set sel0 [expr {$v1ok ? {{inst V1}} : {}}]
            set needsel [expr {$nm eq {deselect-mode}}]
            set got [waitalone2303 $v1ok $arm]
            if {$got ne [list $bits [list 0 $sel0 0 0] [list 0 $sel0 0 0] 1 1]} { puts "FAIL-why: A2303-R-wait-$nm-alone got {$got}" }
            check "R-wait-$nm-alone ($what[expr {$v1ok ? {, V1 selected first} : {}}]; then Tools > `Replay action log...` with a log that holds a comment alone): the command is given up, [expr {$v1ok ? {V1 is still selected} : {nothing is selected}}], nothing is stored and the sheet is not marked modified; the Escape key in that state does the same; ui_state2 is the same after both, and no prompt stands in the status line after the door that the Escape key takes away" \
                $got [list $bits [list 0 $sel0 0 0] [list 0 $sel0 0 0] 1 1]
            set got [waitdoor2303 $v1ok $arm $::LFB2303]
            if {$got ne [list $bits 0 {{inst R77}} 0 0 1 1]} { puts "FAIL-why: A2303-R-wait-$nm-put got {$got}" }
            check "R-wait-$nm-put ($what[expr {$v1ok ? {, V1 selected first} : {}}]; then the door with a log of one put-down): the command is given up before the first line, nothing is stored, the replay ends with the symbol R77 alone selected, the Delete key with the pointer on V1 takes R77 and keeps V1, and `u` brings R77 back" \
                $got [list $bits 0 {{inst R77}} 0 0 1 1]
            set got [waitdoor2303 $needsel $arm $LFK]
            if {$got ne [list $bits 0 {{inst R77}} 0 0 1 1]} { puts "FAIL-why: A2303-R-wait-$nm-click-put got {$got}" }
            check "R-wait-$nm-click-put ($what, [expr {$needsel ? {V1 selected first} : {nothing selected}}]; then the door with a log of a click on RD and one put-down): the command is given up before the first line, nothing is stored, the replay ends with the symbol R77 alone selected, the Delete key takes R77 and keeps V1, and `u` brings R77 back" \
                $got [list $bits 0 {{inst R77}} 0 0 1 1]
        }

        # a click mode beside a tool that waits: one press of the Escape key ends the mode
        # alone there and the tool still waits; the door gives up until nothing waits
        set BESIDE [list \
            wire-rest-d  4194304 1 "V1 clicked, `w`, a wire drawn with `persistent_command` 1 (the wire tool rests), then the key `d` (the deselect mode beside it)" \
                {set ::persistent_command 1 ; pl_click 0 0 ; pl_hover 900 -100 ; pl_key 119 ; pl_click 900 -100 ; pl_hover 1000 -100 ; pl_click 1000 -100 ; update ; pl_key 100 ; update} \
            wire-begun-d 4194304 1 "V1 clicked, `w` and one click (a wire begun), then the key `d`" \
                {pl_click 0 0 ; pl_hover 900 -100 ; pl_key 119 ; pl_click 900 -100 ; pl_hover 960 -100 ; update ; pl_key 100 ; update} \
            line-begun-d 4194304 4 "V1 clicked, Shift-L and one click (a line begun), then the key `d`" \
                {pl_click 0 0 ; pl_hover 900 -100 ; pl_key 76 1 ; pl_click 900 -100 ; pl_hover 960 -100 ; update ; pl_key 100 ; update} \
            hilight-d    4194304 1048576 "`xschem hilight_net_interactive` (the click mode that highlights nets), V1 selected by a script's call, then the key `d`" \
                {xschem hilight_net_interactive ; update ; xschem select instance [pl_idx V1] ; pl_hover 900 -100 ; pl_key 100 ; update}]
        foreach {nm mode tool what arm} $BESIDE {
            set got [waitdoor2303 0 $arm $::LFB2303]
            lassign $got ui0 ui1 sel stored d77 dV1 back
            set u [lindex $ui0 0]
            set got [list [expr {($u & $mode) != 0}] [expr {($u & $tool) != 0}] $ui1 $sel $stored $d77 $dV1 $back]
            if {$got ne {1 1 0 {{inst R77}} 0 0 1 1}} { puts "FAIL-why: A2303-R-beside-$nm the bits before the door {$ui0} got {$got}" }
            check "R-beside-$nm ($what; then the door with a log of one put-down): the mode's bit and the other's bit are both up before the door, nothing waits after it, nothing is stored, the replay ends with the symbol R77 alone selected, the Delete key with the pointer on V1 takes R77 and keeps V1, and `u` brings R77 back" \
                $got {1 1 0 {{inst R77}} 0 0 1 1}
        }

        # a thing on the pointer, a shape begun: the door does not start
        set MOVE {pl_click 0 0 ; pl_hover 0 0 ; pl_key 109 ; pl_hover 60 60 ; update}
        set POLY2 {pl_click 0 0 ; pl_hover 900 -100 ; pick2303 tools {Insert polygon} ; pl_click 900 -100 ; pl_hover 960 -60 ; pl_click 960 -60 ; pl_hover 960 -150 ; update}
        set LFPIN [file join $scratch heldpin2303.log] ; wfile $LFPIN "xschem select_at -40 0\nxschem text 100 100 0 0 word2303 {} 0.4 1 selected"
        set HELD [list \
            move-under-way bench $LFK "V1 clicked, `m`, the pointer moved (V1 hangs on the pointer)" $MOVE \
            copy-in-hand   bench $LFK "RD clicked, `c` (a copy on the pointer)" {pl_click 350 0 ; pl_hover 350 0 ; pl_key 99 ; pl_hover 380 60 ; update} \
            paste-in-hand  bench $LFK "RD copied and pasted (the paste on the pointer)" {copy_paste ; update} \
            symbol-in-hand bench $LFK "V1 clicked, Shift-I (a symbol on the pointer)" {pl_click 0 0 ; pl_hover 620 -280 ; pl_key 73 1 ; pl_hover 630 -270 ; pl_hover 620 -280 ; update} \
            text-in-hand   bench $LFK "V1 clicked, `t`, a text typed (it is on the pointer)" {pl_click 0 0 ; pl_hover 620 -280 ; pl_key 116 ; pl_hover 660 -240 ; update} \
            pin-in-hand    pins  $LFPIN "a symbol sheet, pin A clicked, `xschem add_symbol_pin -place` (a pin on the pointer)" {pl_click -40 0 ; pl_hover 100 100 ; set ::pin_new_name P9 ; set ::pin_new_dir in ; xschem add_symbol_pin -place ; pl_hover 120 120 ; update} \
            rect-begun     bench $LFK "V1 clicked, `r` and one click (a rectangle begun)" {pl_click 0 0 ; pl_hover 900 -100 ; pl_key 114 ; pl_click 900 -100 ; pl_hover 960 -60 ; update} \
            polygon-begun-2 bench $LFK "V1 clicked, Tools > `Insert polygon` and two clicks (a polygon begun of two points)" $POLY2 \
            polygon-begun-3 bench $LFK "V1 clicked, Tools > `Insert polygon` and three clicks (a polygon begun of three points)" "$POLY2 ; pl_click 960 -150 ; pl_hover 900 -180 ; update" \
            arc-begun      bench $LFK "V1 clicked, Tools > `Insert arc` and one click (an arc begun)" {pl_click 0 0 ; pl_hover 900 -100 ; pick2303 tools {Insert arc} ; pl_click 900 -100 ; pl_hover 960 -100 ; update} \
            selrect-drag   bench $LFK "V1 clicked, a selection rectangle being dragged" {pl_click 0 0 ; pl_hover 850 -150 ; lassign [pl_scr 850 -150] sx sy ; xschem callback .drw 4 $sx $sy 0 1 0 0 ; lassign [pl_scr 950 -50] px py ; xschem callback .drw 6 [expr {($sx+$px)/2}] [expr {($sy+$py)/2}] 0 0 0 256 ; xschem callback .drw 6 $px $py 0 0 0 256 ; set ::PL_LAST [list $px $py] ; update} \
            zoombox-begun  bench $LFK "V1 clicked, `z` (a zoom box begun)" {pl_click 0 0 ; pl_hover 850 -150 ; pl_key 122 ; pl_hover 950 -50 ; update} \
            pan            bench $LFK "V1 clicked, a pan with the middle button under way" {pl_click 0 0 ; pl_hover 850 -150 ; lassign [pl_scr 850 -150] sx sy ; xschem callback .drw 4 $sx $sy 0 2 0 0 ; xschem callback .drw 6 [expr {$sx+30}] [expr {$sy+20}] 0 0 0 512 ; update}]
        foreach {nm sheet lf what arm} $HELD {
            set got [held2303 $sheet $arm menu $lf]
            set new [expr {[pl_idx R77] >= 0 || [lsearch -exact [dict get [pl_state] texts] word2303] >= 0}]
            tidy2303
            check "R-held-$nm ($what; then Tools > `Replay action log...` with a log of a click and one put-down): the door does not start: it says once that the log was not replayed and to put the thing down or press Escape, it asks nothing, no replay begins, nothing of the log is on the sheet, and the bits, the sheet with each device's place, the shapes, the selection, the modified mark and the pointer's place are what they were" \
                [list $got $new] [list {1 1 0 0 1} 0]
        }
        # a click mode beside a thing in hand: still not started, and nothing is given up
        set got [held2303 bench "$MOVE ; pl_key 100 ; update" menu $LFK]
        set both [expr {([xschem get ui_state] & 4194304) != 0 && ([xschem get ui_state] & 32) != 0}]
        tidy2303
        check "R-held-move-beside-deselect-mode (V1 clicked, `m`, the pointer moved, then the key `d`: the deselect mode beside a thing in hand; then Tools > `Replay action log...`): the door does not start: said once, asked not at all, no replay begun, everything as it was, and the mode and the move are both still up" \
            [list $got $both] [list {1 1 0 0 1} 1]
        # the question over unsaved work is not reached: a wire drawn first, then the move
        set got [held2303 bench "pl_hover 900 -300 ; pl_key 119 ; pl_click 900 -300 ; pl_hover 1000 -300 ; pl_click 1000 -300 ; pl_key 65307 ; pl_key 65307 ; update ; $MOVE" menu $LFK]
        tidy2303
        check "R-held-move-unsaved (a wire drawn and left unsaved, Escape twice, V1 clicked, `m`, the pointer moved; then the door): the refusal comes before the door's question over unsaved work: said once, asked not at all, no replay begun, everything as it was" \
            $got {1 1 0 0 1}
        # after the refusal a click puts the thing down as ever, and `u` takes that back whole
        bench2303 ; set B0 [list [pl_devs] [pl_wires] [shapes2303]]
        set got [held2303 bench $MOVE menu $LFK]
        pl_click 60 60 ; update idletasks
        set put [list [expr {[xschem get ui_state] & ~8}] [pl_place [pl_state] V1] [sel2303]]
        pl_key 117 ; update idletasks
        set back [expr {[list [pl_devs] [pl_wires] [shapes2303]] eq $B0}]
        pl_key 117 ; update idletasks
        set again [expr {[list [pl_devs] [pl_wires] [shapes2303]] eq $B0}]
        tidy2303
        check "R-held-move-then-click-u (V1 hangs on the pointer at 60,60; the door, refused; then a click there, `u`, `u`): the click puts V1 down at 60,60 with nothing left in hand and V1 selected; one `u` brings the sheet back to the bench whole (each device's place, the wires, the shapes), and a second `u` changes nothing" \
            [list $got $put $back $again] [list {1 1 0 0 1} {0 {60 60} {{inst V1}}} 1 1]
        # the typed door refuses the same way
        if {[winfo exists .ciw.c.e]} {
            set got [held2303 bench $MOVE typed $LFK]
            tidy2303
            check "R-held-move-typed (V1 hangs on the pointer; the door typed in the Command window, `replay_action_log_run <file>`): refused as the menu's entry is: said once, asked not at all, no replay begun, everything as it was" \
                $got {1 1 0 0 1}
        } else {
            puts "skip: A2303-R-held-move-typed, the door typed in the Command window with a thing in hand -- no Command window here"
        }
        # the refusal is said where the designer looks: by the menu's entry the Command window,
        # which lay under the schematic window, is in front of it afterwards; the keyboard is
        # where it was and the thing still hangs
        if {[winfo exists .ciw] && [winfo ismapped .ciw] && [winfo ismapped .]} {
            set ::LFNOW2303 $LFK
            bench2303 ; raise . ; set under [above2303 . .ciw]
            uplevel #0 $MOVE ; update idletasks
            set kb0 [focus] ; set s0 [heldsnap2303] ; set ::shown2303 {}
            pick2303 tools {Replay action log...}
            set front [above2303 .ciw .]
            set said 0 ; foreach l $::shown2303 { if {[string match $::REFUSED2303 $l]} { incr said } }
            set s1 [heldsnap2303]
            if {$s1 ne $s0} { puts "why: A2303-R-held-front before {[lrange $s0 0 1] [lrange $s0 3 end]} after {[lrange $s1 0 1] [lrange $s1 3 end]}" }
            set got [list $under $said $front [expr {[focus] eq $kb0}] [expr {$s1 eq $s0}]]
            tidy2303
            check "R-held-front (the schematic window raised over the Command window, V1 on the pointer; then the door by the menu's entry, refused): the schematic window was above before, the sentence is said once, the Command window is above the schematic window after, the keyboard is in the widget it was in, everything else as it was (the stacking as the window manager answers it, each waited for)" \
                $got {1 1 1 1 1}
        } else {
            puts "skip: A2303-R-held-front, the Command window in front after a refusal -- no mapped Command window here"
        }
        # NOT refused: a script's call of the runner, and the door's line read inside a replay
        # (with a copy on the pointer: the log's put-down is made and selects nothing, as before)
        set COPY {pl_click 350 0 ; pl_hover 350 0 ; pl_key 99 ; pl_hover 380 60 ; update}
        set got [held2303 bench $COPY script $::LFB2303]
        set has [expr {[pl_idx R77] >= 0}] ; set ui [expr {[xschem get ui_state] & ~8}]
        tidy2303
        check "R-held-not-script (a copy on the pointer; the door's runner called by a script with a log of one put-down): not refused: no sentence of a refusal, the replay begins, R77 is on the sheet and the copy is still on the pointer" \
            [list [lrange $got 0 3] $has $ui] [list {1 0 0 1} 1 64]
        set LFIN [file join $scratch heldin2303.log] ; wfile $LFIN "replay_action_log_run [list $::LFB2303] [replay_log_record $::LFB2303]"
        set got [held2303 bench $COPY script $LFIN]
        set has [expr {[pl_idx R77] >= 0}] ; set ui [expr {[xschem get ui_state] & ~8}]
        tidy2303
        check "R-held-not-inside (a copy on the pointer; a script gives a log whose one line is the door's own line, with the record of its file): the door's line read inside a replay is not refused and gives nothing up: no sentence of a refusal, both replays begin, R77 is on the sheet and the copy is still on the pointer" \
            [list [lrange $got 0 3] $has $ui] [list {1 0 0 2} 1 64]

        # the controls of the refusal: a window with nothing under way runs the log
        set QUIET [list \
            selection  "V1 selected"                       {pl_click 0 0 ; update} \
            hilight    "a net highlighted (a wire clicked, `xschem hilight`, a click on an empty place)" {lassign [wiremid2303] wx wy ; pl_click $wx $wy ; xschem hilight ; pl_click 900 -300 ; update} \
            down       "one level down (x1 clicked, `xschem descend`)" {xschem select instance [pl_idx x1] ; xschem descend ; xschem zoom_full ; update} \
            wire-rest  "`w`, a wire drawn with `persistent_command` 1 (the wire tool waits: given up, not refused)" {set ::persistent_command 1 ; pl_hover 900 -100 ; pl_key 119 ; pl_click 900 -100 ; pl_hover 1000 -100 ; pl_click 1000 -100 ; update} \
            crosshair  "the crosshair on, the pointer moved over the sheet" {set ::draw_crosshair 1 ; pl_hover 900 -100 ; pl_hover 920 -120 ; update}]
        foreach {nm what arm} $QUIET {
            set crosshair0 [expr {[info exists ::draw_crosshair] ? $::draw_crosshair : 0}]
            set got [quiet2303 $arm $::LFB2303]
            set sel [sel2303]
            set ::draw_crosshair $crosshair0
            tidy2303
            check "R-quiet-$nm ($what; then Tools > `Replay action log...` with a log of one put-down): not refused: the door says that the log was replayed, one replay begins, and the symbol R77 is alone selected at the end" \
                [list $got $sel] [list {0 1 1 0} {{inst R77}}]
        }
        # a read-only window is quiet too: the door starts, and the window itself turns the
        # put-down's line away (the replay stops at that line, as any line that fails)
        set got [quiet2303 {xschem set readonly 1 ; pl_click 0 0 ; update} $::LFB2303]
        set sel [sel2303] ; set has [expr {[pl_idx R77] >= 0}]
        catch {xschem set readonly 0}
        tidy2303
        check "R-quiet-readonly (a read-only window (`xschem set readonly 1`), V1 selected; then the door with a log of one put-down): not refused by the door: one replay begins; the read-only window turns the put-down's line away, the door says that the replay stopped there, R77 is not on the sheet and V1 is still selected" \
            [list $got $sel $has] [list {0 0 1 1} {{inst V1}} 0]

        # a Waveforms window open beside the sheet (the wave suites' fixture viewer, which this
        # suite has with the session log), the pointer back on the sheet, V1 clicked
        if {[info procs ms_session] ne {} && [info exists ::ms_raw]} {
            closetabs2303 ; set ::WK2303 {}
            set got [quiet2303 {set ::WK2303 [ms_session w2303_[incr ::WN2303] tbms] ; ms_both $::ms_raw 1.0 ; pcall wviewer::open $::WK2303 ; ms_ready $::WK2303 ; pcall wviewer::attach_raw $::WK2303 $::ms_raw tran ; pcall wviewer::add_trace $::WK2303 0 v(a) ; update ; wenter2303 .drw 100 100 ; wclick2303 0 0 ; update} $::LFB2303]
            set sel [sel2303] ; set up [expr {$::WK2303 ne {} && [winfo exists [wviewer::window_for $::WK2303].drw]}]
            if {$::WK2303 ne {}} { ms_done $::WK2303 ; update }
            xschem callback .drw 7 0 0 0 0 0 0 ; update idletasks
            tidy2303 ; tabsclean2303 ; closetabs2303
            check "R-quiet-waveforms (a Waveforms window open beside the sheet, the pointer back on the sheet, V1 clicked; then Tools > `Replay action log...` with a log of one put-down): not refused: the Waveforms window was up, the door says that the log was replayed, one replay begins, and the symbol R77 is alone selected at the end" \
                [list $up $got $sel] [list 1 {0 1 1 0} {{inst R77}}]
        } else {
            puts "skip: A2303-R-quiet-waveforms, the door with a Waveforms window open beside the sheet -- the wave fixture is loaded with the session log only (--logdir, and the display lane of the full regression)"
        }
        # the door's own line read while a log is being given again (the record of a person's
        # door, which gave the tool up): the tool is given up there too, and nothing is refused
        set REC [replay_log_record $::LFB2303]
        set WALONE {pl_hover 900 -100 ; pl_key 119 ; update}
        set got [inside2303 $WALONE "replay_action_log_run [list $::LFB2303] $REC"]
        if {$got ne [list 65536 0 {{inst R77}} 1 {0 1}]} { puts "FAIL-why: A2303-R-inside-record got {$got}" }
        check "R-inside-record (V1 clicked, `w`; a script gives a log whose one line is the door's line with the record of its file): the wire command is given up where that line's file begins to run, and the replay ends with R77 alone selected" \
            $got [list 65536 0 {{inst R77}} 1 {0 1}]
        set got [inside2303 {update} "replay_action_log_run [list $::LFB2303] $REC"]
        check "R-inside-record-quiet (the control; V1 clicked, nothing armed; the same log): the replay ends with R77 alone selected, as before" \
            $got [list 0 0 {{inst R77}} 1 {0 1}]
        set got [inside2303 $WALONE "replay_action_log_run [list $::LFB2303]"]
        check "R-inside-norecord (the control; V1 clicked, `w`; the door's line with no record): the replay stops at that line as before: the wire command is still armed, V1 is still selected and nothing of the file is on the sheet" \
            $got [list 65536 65536 {{inst V1}} 0 {0 0}]
        set got [inside2303 $WALONE "replay_action_log_run [list $::LFB2303] [lindex $REC 0] 00000000"]
        check "R-inside-otherfile (the control; V1 clicked, `w`; the door's line with the record of another file): the replay stops at that line as before: the wire command is still armed, V1 is still selected and nothing of the file is on the sheet" \
            $got [list 65536 65536 {{inst V1}} 0 {0 0}]
        set got [inside2303 $WALONE "replay_action_log_dialog"]
        if {$got ne [list 65536 0 {{inst R77}} 1 {0 1}]} { puts "FAIL-why: A2303-R-inside-chooser got {$got}" }
        check "R-inside-chooser (V1 clicked, `w`; a script gives a log whose one line is the door's chooser, answered here with the file): the wire command is given up where the chosen file begins to run, and the replay ends with R77 alone selected" \
            $got [list 65536 0 {{inst R77}} 1 {0 1}]

        # two tabs: the tool armed in the tab that is not in front stays; the lines act in front
        if {[winfo exists .tabs.add]} {
            closetabs2303
            set ::LFNOW2303 $::LFB2303
            bench2303 ; pl_hover 900 -100 ; pl_key 119 ; update idletasks
            set ui0 [expr {[xschem get ui_state] & ~8}]
            .tabs.add invoke ; update
            set front [xschem get current_win_path]
            pick2303 tools {Replay action log...} ; update idletasks
            set here [list [expr {[xschem get ui_state] & ~8}] [expr {[pl_idx R77] >= 0}] [sel2303]]
            xschem new_schematic switch .drw {} 0 ; update idletasks
            set first [list [expr {[xschem get ui_state] & ~8}] [expr {[pl_idx R77] >= 0}]]
            tidy2303 ; tabsclean2303 ; closetabs2303
            check "R-tab-not-in-front (`w` in the first tab, the `+` of the tab bar, then Tools > `Replay action log...` with the second tab in front): the log's lines act in the tab in front (R77 is there, alone selected) and the wire command of the first tab is still armed, with no R77 there" \
                [list $ui0 [expr {$front ne {.drw}}] $here $first] [list 65536 1 {0 1 {{inst R77}}} {65536 0}]
        } else {
            puts "skip: A2303-R-tab-not-in-front, a tool armed in the tab that is not in front -- no tab bar here"
        }

        if {[logfile] eq {}} {
            puts "skip: A2303-R-relog-typed-wire, R-relog-typed-wire-begun, R-beside-relog-*, R-held-relog and R-held-lines, the session's own log after the door -- the log is off here (--nolog); they run with --logdir and on the display lane of the full regression"
        } else {
            # a start that is itself a line of the log (`xschem wire` typed), then the door: the
            # session's own log given again in a fresh xschem ends as the session
            set DOOR {pick2303 tools {Replay action log...} ; update idletasks}
            foreach {nm what steps} [list \
                typed-wire       "V1 clicked, `xschem wire` typed in the Command window (the wire command waits), Tools > `Replay action log...`" "pl_click 0 0 ; pl_hover 900 -100 ; typed2303 {xschem wire} ; $DOOR" \
                typed-wire-begun "V1 clicked, `xschem wire` typed, one click (a wire begun), Tools > `Replay action log...`" "pl_click 0 0 ; pl_hover 900 -100 ; typed2303 {xschem wire} ; pl_click 900 -100 ; pl_hover 960 -100 ; update ; $DOOR"] {
                set ::TB $::TB_BENCH ; set ::LFNOW2303 $::LFB2303 ; set ::FRESHDISP2303 1
                set rc [catch {session $U2303 $steps {{pl_hover 0 0 ; pl_key 65535}}} r]
                set ::FRESHDISP2303 0
                if {$rc} {
                    puts "FAIL-why: A2303-R-relog-$nm RAISED $r" ; set got raised
                } else {
                    lassign [parts $r] lines sess more
                    lassign [dict get $r child] ran clean cend csteps
                    set got [list [lsearch -exact $lines {xschem wire}] [string match {replay_action_log_run *} [lindex $lines end]] [dict get $sess sel] [dict get $sess inhand] \
                                 [expr {$ran && $clean == 1}] [expr {$sess eq $cend}] [expr {[lindex $more 0] eq [lindex $csteps 0]}]]
                    if {$got ne [list 1 1 {{inst R77}} 0 1 1 1]} { puts "FAIL-why: A2303-R-relog-$nm got {$got} lines {[nopick $lines]} ; session sel {[dict get $sess sel]} in hand [dict get $sess inhand], fresh sel {[expr {$cend eq {} ? {?} : [dict get $cend sel]}]} in hand [expr {$cend eq {} ? {?} : [dict get $cend inhand]}]" }
                }
                check "R-relog-$nm ($what; then that session's OWN log given again in a fresh xschem with a display): the session's second line is `xschem wire` and its last the door's own, the session ends with R77 alone selected and nothing armed; the fresh xschem ends as the session did, and the Delete key with the pointer on V1 takes there what it takes in the session" \
                    $got [list 1 1 {{inst R77}} 0 1 1 1]
                tidy2303
            }
            # the deselect mode beside the wire tool, then the door: the session's own log given
            # again ends as the session; so do the same without the key `d` and the key alone
            set WREST {pl_hover 900 -100 ; pl_key 119 ; pl_click 900 -100 ; pl_hover 1000 -100 ; pl_click 1000 -100 ; update}
            set WBEG {pl_hover 900 -100 ; pl_key 119 ; pl_click 900 -100 ; pl_hover 960 -100 ; update}
            foreach {nm what steps} [list \
                wire-rest-d    "V1 clicked, `w`, a wire drawn, the key `d`, Tools > `Replay action log...`" "pl_click 0 0 ; $WREST ; pl_key 100 ; update ; $DOOR" \
                wire-begun-d   "V1 clicked, `w` and one click (a wire begun), the key `d`, Tools > `Replay action log...`" "pl_click 0 0 ; $WBEG ; pl_key 100 ; update ; $DOOR" \
                wire-rest-no-d "the control without the key `d`: V1 clicked, `w`, a wire drawn, Tools > `Replay action log...`" "pl_click 0 0 ; $WREST ; $DOOR" \
                d-alone        "the control without the wire: V1 clicked, the key `d`, Tools > `Replay action log...`" "pl_click 0 0 ; pl_hover 900 -100 ; pl_key 100 ; update ; $DOOR"] {
                set ::TB $::TB_BENCH ; set ::LFNOW2303 $::LFB2303 ; set ::FRESHDISP2303 1
                set rc [catch {session $U2303 $steps {{pl_hover 0 0 ; pl_key 65535} {pl_key 117} {pl_key 117}}} r]
                set ::FRESHDISP2303 0
                if {$rc} {
                    puts "FAIL-why: A2303-R-beside-relog-$nm RAISED $r" ; set got raised
                } else {
                    lassign [parts $r] lines sess more
                    lassign [dict get $r child] ran clean cend csteps
                    set got [list [string match {replay_action_log_run *} [lindex $lines end]] [dict get $sess sel] [dict get $sess inhand] \
                                 [expr {$ran && $clean == 1}] [expr {$sess eq $cend}] [expr {$more eq $csteps}]]
                    if {$got ne [list 1 {{inst R77}} 0 1 1 1]} { puts "FAIL-why: A2303-R-beside-relog-$nm got {$got} lines {[nopick $lines]} ; session sel {[dict get $sess sel]} in hand [dict get $sess inhand], fresh sel {[expr {$cend eq {} ? {?} : [dict get $cend sel]}]} in hand [expr {$cend eq {} ? {?} : [dict get $cend inhand]}]" }
                }
                check "R-beside-relog-$nm ($what; then that session's OWN log given again in a fresh xschem with a display): the session's last line is the door's own, the session ends with R77 alone selected and nothing armed; the fresh xschem ends as the session did, and the Delete key with the pointer on V1, `u` and `u` again leave there what they leave in the session" \
                    $got [list 1 {{inst R77}} 0 1 1 1]
                tidy2303
            }
            # the session's own log after a refusal: the refusal is no replay
            set ::TB $::TB_BENCH ; set ::LFNOW2303 $LFK ; set ::FRESHDISP2303 1
            set rc [catch {session $U2303 "$MOVE ; $DOOR ; pl_click 60 60 ; update idletasks" {{pl_hover 60 60 ; pl_key 65535}}} r]
            set ::FRESHDISP2303 0
            if {$rc} {
                puts "FAIL-why: A2303-R-held-relog RAISED $r" ; set got raised ; set lines {}
            } else {
                lassign [parts $r] lines sess more
                lassign [dict get $r child] ran clean cend csteps
                set got [list [llength [lsearch -all -glob $lines {replay_action_log_run *}]] [dict get $sess sel] [dict get $sess inhand] [pl_place $sess V1] [expr {[lsearch -exact [pl_names $sess] R77] >= 0}] \
                             [expr {$ran && $clean == 1}] [expr {$sess eq $cend}] [expr {[lindex $more 0] eq [lindex $csteps 0]}] [expr {[lsearch -exact [pl_names [lindex $more 0]] V1] >= 0}]]
                if {$got ne [list 0 {{inst V1}} 0 {60 60} 0 1 1 1 0]} { puts "FAIL-why: A2303-R-held-relog got {$got} lines {[nopick $lines]}" }
            }
            check "R-held-relog (V1 hangs on the pointer, Tools > `Replay action log...` is refused, a click puts V1 down at 60,60; then that session's OWN log given again in a fresh xschem with a display): the log holds no line of a replay, the session ends with V1 at 60,60 and selected and nothing of the refused log on the sheet; the fresh xschem ends as the session did, and the Delete key takes V1 in both" \
                $got [list 0 {{inst V1}} 0 {60 60} 0 1 1 1 0]
            set cm {} ; foreach l $lines { if {[string match {#*} $l]} { lappend cm $l } }
            check "R-held-lines (the same session's lines): the refused door left the comment of a door given up, as the door's other refusals do, and no other comment" \
                $cm [list {# declined: replay_action_log_dialog}]
            tidy2303
        }
        doorstand2303 0
    }
}

# ── a session of fifty gestures: how many lines the log's file and the Command window hold ─
# The session whose lines were counted when this issue was sized (the user's settings; clicks,
# placements begun by their keys, wires, drags, a copy, a paste, a rectangle, deletes, `u`, a
# zoom), on the bench with a free wire and a text beside it. A keyed placement at (x, y), put
# down or given up:
proc keyed2303 {kind x y {giveup 0}} {
    pl_hover $x $y
    switch $kind { sym { pl_key 73 1 } txt { pl_key 116 } lab { pl_key 76 9 } }
    pl_hover [expr {$x + 10}] [expr {$y + 10}] ; pl_hover $x $y
    if {$giveup} { pl_key 65307 } else { pl_click $x $y }
}
proc wire2303 {x1 y1 x2 y2} { pl_hover $x1 $y1 ; pl_key 119 ; pl_click $x1 $y1 ; pl_hover $x2 $y2 ; pl_click $x2 $y2 ; pl_key 65307 ; pl_key 65307 }
set G50 {
    {pl_click 0 0}
    {keyed2303 sym 100 -400}
    {keyed2303 sym 300 -400}
    {wire2303 140 -400 260 -400}
    {keyed2303 sym 500 -400}
    {wire2303 340 -400 460 -400}
    {keyed2303 lab 60 -400}
    {keyed2303 lab 540 -400}
    {keyed2303 txt 100 -470}
    {pl_click 300 -400}
    {pl_drag 300 -400 300 -360}
    {pl_key 117}
    {pl_click 700 -200}
    {keyed2303 sym 700 -400}
    {keyed2303 sym 900 -400}
    {wire2303 740 -400 860 -400}
    {pl_click 700 -400}
    {pl_click 900 -400 1}
    {pl_hover 900 -400 ; pl_key 99 ; pl_hover 900 -250 ; pl_click 900 -250}
    {pl_click 1000 -200}
    {pl_drag 650 -460 950 -340}
    {pl_key 65535}
    {pl_key 117}
    {keyed2303 txt 300 -470}
    {keyed2303 sym 1100 -400 1}
    {pl_click 200 0}
    {pl_key 99 4}
    {pl_hover 200 -250 ; pl_key 118 4 ; pl_hover 220 -250 ; pl_click 220 -250}
    {pl_click 350 0}
    {pl_drag 350 0 380 0}
    {pl_key 117}
    {keyed2303 lab 400 -470}
    {wire2303 100 -520 300 -520}
    {wire2303 300 -520 300 -560}
    {pl_click 500 0}
    {pl_click 200 0 4}
    {keyed2303 sym 100 -600}
    {keyed2303 txt 500 -470}
    {pl_click 100 -600}
    {pl_key 65535}
    {pl_key 117}
    {wire2303 500 -520 700 -520}
    {wire2303 700 -520 700 -560}
    {wire2303 700 -560 900 -560}
    {pl_click 0 0}
    {pl_drag 0 0 -40 0}
    {pl_click 1000 -200}
    {keyed2303 sym 300 -600}
    {pl_key 102}
    {pl_click 200 0}
}
group K {
    if {[logfile] eq {}} {
        puts "skip: A2303-K1, the session of fifty gestures and the count of its lines -- the log is off here (--nolog); it runs with --logdir and on the display lane of the full regression"
    } else {
        set fd [open $TB_BENCH] ; set b [read -nonewline $fd] ; close $fd
        set FIFTY [file join $scratch fifty2303.sch]
        wfile $FIFTY "$b\nN 600 -100 700 -100 {}\nN 700 -100 700 -40 {}\nT {hello 2303} 600 60 0 0 0.4 0.4 {}\n"
        set ::TB $FIFTY ; set ::TXTSEQ {} ; set ::SYMRET [file join $::scratch blk.sym]
        # (the last click's line is held until the next line of the log: the steps end with the
        # mark of their end, so that the Command window has been told that click's line too)
        set steps {set ::shown2303 {} ; set ::RAISED50 {} ; set g_ 0 ; foreach s_ $::G50 { incr g_ ; if {[catch {uplevel #0 $s_} e_]} { lappend ::RAISED50 "$g_ $e_" } ; update idletasks } ; xschem log_action {# end of the steps} ; set ::SHOWN50 $::shown2303}
        set rc [catch {session "$U2303 ; set ::draw_crosshair 1 ; set ::snap_cursor 1 ; set ::en_pin_select 1 ; set ::escape_deselects 0" $steps {{pl_key 65535}}} r]
        set ::TB $::TB_BENCH
        catch {xschem abort_operation} ; esc ; esc
        if {$rc} {
            puts "FAIL-why: A2303-K1 RAISED $r"
            check "K1 the session of fifty gestures ran" $rc 0
        } else {
            lassign [parts $r] lines sess more
            lassign [dict get $r child] ran clean cend csteps
            set shown {} ; foreach l $::SHOWN50 { if {[string trim $l] ne {} && $l ne {# end of the steps}} { lappend shown $l } }
            set unshown $lines
            foreach l $shown { set i [lsearch -exact $unshown $l] ; if {$i >= 0} { set unshown [lreplace $unshown $i $i] } }
            set word [llength [lsearch -all -glob $lines {* selected}]]
            set kinds {} ; foreach l $lines { dict incr kinds [join [lrange [split $l] 0 1]] }
            set got [list [llength $::G50] [llength [lsearch -all -glob $::G50 {keyed2303 *}]] [llength [lsearch -all -regexp $::G50 {^keyed2303 \S+ \S+ \S+ 1$}]] \
                         $::RAISED50 [llength $lines] [llength $shown] [nopick $unshown] [nstart2303 $lines] $word \
                         [expr {$ran && $clean == 1}] [expr {$sess eq $cend}] [expr {[lindex $more 0] eq [lindex $csteps 0]}]]
            set exp [list 50 14 1 {} 52 51 [list $::START2303] 1 13 1 1 1]
            if {$got ne $exp || $::WHY2303} {
                puts "[expr {$got ne $exp ? {FAIL-why} : {lines-of}}]: A2303-K1 got {$got} ; the file's lines by command: $kinds ; the end: session sel {[dict get $sess sel]} devices [llength [dict get $sess devs]] wires [llength [dict get $sess wires]] texts {[dict get $sess texts]} ; fresh sel {[expr {$cend eq {} ? {?} : [dict get $cend sel]}]} devices [expr {$cend eq {} ? {?} : [llength [dict get $cend devs]]}] wires [expr {$cend eq {} ? {?} : [llength [dict get $cend wires]]}]"
            }
            check "K1 a session of fifty gestures in the user's settings (clicks, fourteen placements begun by their keys of which one is given up, wires, drags, a copy, a paste, a rectangle, deletes, `u`, a zoom): none raised; the log's file gained 52 lines and the Command window was told 51: the one line more is `xschem unselect_all 1 start`, in the file alone; thirteen put-downs' lines end with the word `selected` and no put-down has a line more; the lines given again in a fresh xschem end as the session did, and the Delete key after them takes what it takes in the session" \
                $got $exp
        }
        tidy2303
    }
}

set ::TB $::TB_BENCH
rename enter_text {} ; rename enter_text_2303 enter_text
rename load_file_dialog {} ; rename load_file_dialog_2303 load_file_dialog
if {$NFB0 eq {UNSET}} { unset -nocomplain ::new_file_browser } else { set ::new_file_browser $NFB0 }
finish
