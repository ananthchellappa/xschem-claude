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
# The other parts of the issue add their rows under letters of their own (S, F and W are
# taken; E is the fixture's).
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
rename enter_text enter_text_2303
proc enter_text {args} { set ::tctx::retval hello2303 ; set ::props {} ; return }
rename load_file_dialog load_file_dialog_2303
proc load_file_dialog {args} { return [file join $::scratch blk.sym] }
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
        set KINDS {
            text-key      bench {pl_hover 620 -280 ; pl_key 116}        {xschem text 640 -260 0 0 hello2303 {} 0.4 1 selected} 1 {{text hello2303}}
            symbol-key    bench {pl_hover 620 -280 ; pl_key 73 1}       {xschem instance *blk.sym 640 -260 0 0 * selected} 1 {{inst x2}}
            label-key     bench {pl_hover 620 -280 ; pl_key 76 9}       {xschem instance *lab_wire.sym 640 -260 0 0 * selected} 1 {{inst p1}}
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
            check "W-user-label-on-wire-$variant ([expr {$variant eq {sel} ? {RD clicked first} : {nothing selected}}]; a net label by its key, put down on V1's upper wire at 0 -60): the put-down's line is `xschem instance *lab_wire.sym 0 -60 0 0 * selected`, the log gained [expr {1 + $extra}] line(s), the session ends with the label alone selected; the lines given again here and in a fresh xschem end as the session did (the wires too), and so do the Delete key, `u`, `u`, `U` after them" \
                [list [string match {xschem instance *lab_wire.sym 0 -60 0 0 * selected} [lindex $lines end]] [llength $lines] [dict get $sess sel] $ok] \
                [list 1 [expr {1 + $extra}] {{inst p1}} 1]
            tidy2303
        }
    }
}

set ::TB $::TB_BENCH
rename enter_text {} ; rename enter_text_2303 enter_text
rename load_file_dialog {} ; rename load_file_dialog_2303 load_file_dialog
if {$NFB0 eq {UNSET}} { unset -nocomplain ::new_file_browser } else { set ::new_file_browser $NFB0 }
finish
