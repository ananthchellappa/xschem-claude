# tests/headless/calc_number_token_child.tcl -- a HELPER of
# test_calc_number_token_2163.tcl (band NT14), deliberately not named test_*:
# it is no suite and prints no banner.  The parent starts it in a child xschem
# with LC_ALL=C in the environment, where Tcl reads every script in iso8859-1
# and not in UTF-8 (issue 2163, the closing read's F2).  It asks both halves of
# the number rule about `5` followed by one character above 7F, and what the
# Calculator's road answers.  THIS FILE IS ASCII ONLY: every character above
# 7F is made with `format %c`, so the file reads the same in any encoding.
# Driven by environment variables: NT_RAW the results file, NT_OUT the answer.
set out [open $::env(NT_OUT) w]
catch {xschem raw clear}
xschem raw read $::env(NT_RAW) tran
set names [split [string trim [xschem raw list]] "\n"]
foreach {nm cp} {ohm 0x2126 omega 0x03a9 degree 0x00b0 copyright 0x00a9 Acirc 0x00c2
                 acirc 0x00e2 brokenbar 0x00a6 Icirc 0x00ce micro 0x00b5 eacute 0x00e9} {
    set t "5[format %c $cp]"
    catch {xschem raw add ch_$nm}
    catch {xschem raw set ch_$nm 2 -777}
    catch {xschem raw add ch_$nm "v(out) $t *"}
    set v {}
    catch {set v [xschem raw value ch_$nm 2]}
    set e [expr {$v == -777 ? {REFUSED} : $v}]
    set c [expr {[wviewer::validate_rpn "v(out) $t *" $names] eq {} ? {passes} : {refuses}}]
    set d [calc::eval_rpn "v(out) $t *" 0 0]
    set ok ? ; set val {} ; set msg {}
    catch {set ok [dict get $d ok]} ; catch {set val [dict get $d value]} ; catch {set msg [dict get $d msg]}
    puts $out [list $nm engine $e check $c mirror [wviewer::rpn_number $t] ok $ok value $val said [expr {$msg ne {}}]]
}
puts $out [list encoding [encoding system]]
close $out
exit 0
