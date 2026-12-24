## test_overbar_2389.tcl -- issue 2389: the overbar. A wire label, a pin of the sheet or a
## text that carries the attribute overbar=true shows a name that begins with an underscore
## WITHOUT the underscore and with a straight bar above it; for a bus, each member of the comma
## list by itself, and the bar ends before the range. Display only: the name is what it was in
## the netlist and everywhere else.
##
## Run:  tests/headless/run_suites.sh [--nogui|--logdir] test_overbar_2389
##
## S  (every arm) the rule as a table of strings, asked of the renderer (`xschem overbar_split`)
## A  (every arm) who carries the tick: the box of a ticked label follows the name as drawn;
##    the words that read as true and as false; an instance that is no label or pin
## E  (every arm) the exports: SVG and PostScript, with the font's text and with the vector
##    font; the bar where the tick is, none where it is not
## N  (every arm) the netlist of a sheet with ticked labels and pins, in every format, is the
##    netlist of the same sheet with no tick, byte for byte
## Y  (every arm) the symbol made from a sheet: the text of a ticked pin carries the tick, on
##    the four roads that write a symbol's pins from a sheet's pins; an instance of the block;
##    the form of a symbol's own pin; what Modify says where the ticks differ
## Z  (every arm) the fit and the zoom: Zoom full of a sheet whose edges are ticked names is
##    one view after any zooms, its exports the same bytes; a zoom moves the strip above the
##    bar and nothing else of an instance's boxes; the undo in memory
## Q  (every arm; the PNG with a display) the picture of a selection: the bar of a ticked
##    name at the selection's edge is inside the cut, in SVG and PNG, with a size given and
##    with none; the same file after any zooms; the kept boxes after it; the selection's extent
## D  (a display) the bar as pixels: over the name, above the letters, none over the range,
##    at two zooms, at the four rotations and both flips, for a wire label, pins of the three
##    directions, a label on the left and on the right, a block's pin; none without the tick;
##    the box of a barred label and of a barred text, selected, under the pointer and in hand:
##    its edge above the bar with a clear row between, and nothing left behind
## F  (a display, real keys and a real pointer) the Add Wire Label form's box, the tick kept
##    for the next label and after the form was closed, the Add Pin form's box, the box of
##    Edit Properties and of Edit Pin, one `u`; with a session log: its lines given again in a
##    second xschem end at the same sheet; the Add Pin form by the keyboard alone; the form of
##    a symbol's own pin
## A build without cairo prints `skip:` for the rows that read a text of the SVG file or the
## letters of the screen.
source [file join [file dirname [info script]] scratch.tcl]

set fail 0; set npass 0
proc check {name got exp} {
  global fail npass
  if {$got eq $exp} { puts "ok:   $name"; incr npass } \
  else { puts "FAIL: $name -> {$got} (exp {$exp}) : FAIL"; incr fail }
}
## The closing lines: the completion line is printed only by a run with no red row.
proc finish {} {
  global fail npass
  if {$fail == 0} {
    puts "OVERALL: ok ($npass checks)"
    puts "RESULT: ALL PASS ($npass checks)"
  } else {
    puts "RESULT: $fail FAILED ($npass passed)"
  }
  flush stdout
  exit [expr {$fail == 0 ? 0 : 1}]
}
set no_recent_files 1
set ::autosave_backup 0
set here [file normalize [file dirname [info script]]]
set repo [file normalize [file join $here .. ..]]
set S [test_scratch overbar_2389]
set GUI [expr {[info exists ::has_x] && $::has_x && [info commands winfo] ne {}}]
## Some rows read what only a build with cairo has: a text of the SVG file written as text
## with its bar as a path of the file's own, and the bar of the screen's letters. A build
## without cairo draws every text with the vector font; there those rows print `skip:`.
set CAIRO [expr {![catch {xschem get overbar_measures} r] && $r == 1}]
proc ccheck {name got exp} {
  if {$::CAIRO} { check $name $got $exp ; return }
  regexp {^\S+} $name id
  puts "skip: $id-2389 [string range $name [string length $id] 90]... (this build has no cairo: its texts are strokes of the vector font)"
}
proc wfile {p body} { set f [open $p w]; puts $f $body; close $f }
proc rfile {p} { set f [open $p r]; fconfigure $f -translation binary; set t [read $f]; close $f; return $t }
proc ::store_geom {args} {}
proc settle {} { if {$::GUI} { update ; after 60 ; update } }
set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nE {}"

## ---------------------------------------------------------------------------------------------
## S -- the rule, as the renderer answers it: the string as drawn, and each bar as the place
## of its first character and the place after its last one
foreach {tag in drawn bars what} {
  S1  {name1,_name2,name3} {name1,name2,name3} {6 11}   {the user's own example: the bar over the second member only}
  S2  {_data[3:0]}         {data[3:0]}         {0 4}    {a bus with a range: the bar over the name, the range plain}
  S3  {a,_b[7:0],c}        {a,b[7:0],c}        {2 3}    {a ranged member inside a list}
  S4  {_}                  {_}                 {}       {a member that is only an underscore is drawn as written}
  S5  {__x}                {_x}                {0 2}    {ONE underscore is taken: a second one belongs to the name}
  S6  {_[3:0]}             {_[3:0]}            {}       {nothing but a range after the underscore: as written}
  S7  { _a b ,c}           { a b ,c}           {1 4}    {blanks before the member are kept and looked past, blanks at its end are not under the bar}
  S8  {plain,names}        {plain,names}       {}       {no member begins with an underscore: nothing changes}
  S9  {a_b,c_,d__e}        {a_b,c_,d__e}       {}       {an underscore inside or at the end of a name is a letter of it}
  S10 {_a,_b}              {a,b}               {0 1 2 3} {two barred members: two bars, the comma between them plain}
  S11 {2*_x,_y[1:0],_}     {2*_x,y[1:0],_}     {5 6}    {a member that begins with a count is not barred}
} {
  check "$tag the rule: $what" [xschem overbar_split $in] [list $drawn $bars]
}
check "S12 a line end separates members as a comma does (a label drawn stacked has line ends for its commas)" \
  [xschem overbar_split "x\n_y\n_z\[1:0\]"] [list "x\ny\nz\[1:0\]" {2 3 4 5}]
check "S13 the places count characters, also behind a letter of several bytes" \
  [xschem overbar_split "é,_éé\[1:0\]"] [list "é,éé\[1:0\]" {2 4}]
check "S14 the question needs its string and says so" \
  [list [catch {xschem overbar_split} e] $e] {1 {xschem overbar_split: needs the string}}

## ---------------------------------------------------------------------------------------------
## A -- who carries the tick. The fixture: every line is `tag symbol name attributes`; instance
## numbers follow the order of the lines.
set LAB {
  t_user  lab_pin.sym  {name1,_name2,name3} {overbar=true}
  u_user  lab_pin.sym  {name1,_name2,name3} {}
  t_bus   lab_pin.sym  {_data[3:0]}         {overbar=true}
  u_bus   lab_pin.sym  {_data[3:0]}         {}
  t_one   lab_pin.sym  {_data}              {overbar=true}
  t_1     lab_pin.sym  {_data}              {overbar=1}
  t_yes   lab_pin.sym  {_data}              {overbar=yes}
  u_false lab_pin.sym  {_data}              {overbar=false}
  u_0     lab_pin.sym  {_data}              {overbar=0}
  u_one   lab_pin.sym  {_data}              {}
  t_ipin  ipin.sym     {_RESET}             {overbar=true}
  u_ipin  ipin.sym     {_RESET}             {}
  t_opin  opin.sym     {_READY}             {overbar=true}
  u_opin  opin.sym     {_READY}             {}
  t_iopin iopin.sym    {_SDATA}             {overbar=true}
  u_iopin iopin.sym    {_SDATA}             {}
  t_wire  lab_wire.sym {_write}             {overbar=true}
  u_wire  lab_wire.sym {_write}             {}
  t_plain lab_pin.sym  {plain}              {overbar=true}
  u_plain lab_pin.sym  {plain}              {}
}
set body $head ; set n 0 ; set y 0
foreach {tag sym lab attr} $LAB {
  append body "\nC {$sym} 0 $y 0 0 {name=l$n lab=$lab[expr {$attr ne {} ? " $attr" : {}}]}"
  set IDX($tag) $n ; incr n ; incr y 100
}
## a resistor with the attribute: no label, no pin
append body "\nC {res.sym} 400 0 0 0 {name=R1 value=1k overbar=true}" ; set IDX(t_res) $n ; incr n
append body "\nC {res.sym} 600 0 0 0 {name=R2 value=1k}" ; set IDX(u_res) $n ; incr n
## a text of the sheet with the tick, and its twin
append body "\nT {_free,text} 400 300 0 0 0.4 0.4 {overbar=true}"
append body "\nT {_free,text} 400 400 0 0 0.4 0.4 {}"
wfile [file join $S a.sch] $body
xschem load [file join $S a.sch]
settle
## A box is measured in the letters' pixels at the zoom of its measure: the boxes of this
## sheet are all brought to the one zoom it is seen at, so that a label and its twin compare
xschem update_all_sym_bboxes
proc box {i} {
  set l [lindex [split [xschem instance_bbox $i] "\n"] 0]
  lassign [lrange [split $l] 1 4] x1 y1 x2 y2
  return [list $x1 $y1 $x2 $y2]
}
proc bw {tag} { lassign [box $::IDX($tag)] x1 y1 x2 y2 ; return [expr {round(($x2 - $x1) * 100)}] }
proc bh {tag} { lassign [box $::IDX($tag)] x1 y1 x2 y2 ; return [expr {round(($y2 - $y1) * 100)}] }
check "A1 the sheet came up whole" [xschem get instances] $n
## the box as the wiring code reads it
proc wh {tag} { lassign [lrange [split [xschem instance_bbox $::IDX($tag) wiring]] 1 4] x1 y1 x2 y2 ; return [expr {round(($y2 - $y1) * 100)}] }
## two heights of boxes that stand at different places of the sheet: the same to two
## hundredths of a unit (the boxes are given in six figures)
proc near {a b} { return [expr {abs($a - $b) <= 2}] }
proc ww {tag} { lassign [lrange [split [xschem instance_bbox $::IDX($tag) wiring]] 1 4] x1 y1 x2 y2 ; return [expr {round(($x2 - $x1) * 100)}] }
check "A2 a ticked label's box is narrower than its twin's with no tick (the box is that of the name AS DRAWN: the underscore is not there) and never lower: it holds a strip above the bar, of less than a third of the letters' height and five pixels" \
  [list [expr {[bw t_one] < [bw u_one]}] [expr {[bh t_one] >= [bh u_one]}] [expr {[bh t_one] - [bh u_one] < 100 * (0.34 * 0.33 * 52 + 5 * [xschem get zoom])}] [expr {[bw t_user] < [bw u_user]}] [expr {[bw t_bus] < [bw u_bus]}]] {1 1 1 1 1}
check "A2b the strip is the box's alone: the box the wiring code reads is as high as the twin's, and as wide as the ticked label's own box; a label with no tick, with the attribute false or 0, or ticked with no underscore in its name has the box of its twin; the ticked label's own box is never the lower of its two" \
  [list [near [wh t_one] [wh u_one]] [expr {[ww t_one] == [bw t_one]}] [near [bh u_false] [bh u_one]] [near [bh u_0] [bh u_one]] [near [bh t_plain] [bh u_plain]] [near [wh u_one] [bh u_one]] [expr {[bh t_one] >= [wh t_one]}]] {1 1 1 1 1 1 1}
check "A3 the attribute is read as the tree's other true/false attributes: 1 and yes tick it, false and 0 do not" \
  [list [expr {[bw t_1] == [bw t_one]}] [expr {[bw t_yes] == [bw t_one]}] [expr {[bw u_false] == [bw u_one]}] [expr {[bw u_0] == [bw u_one]}]] {1 1 1 1}
check "A4 pins of the three directions and a wire label of the other kind take the tick too" \
  [list [expr {[bw t_ipin] < [bw u_ipin]}] [expr {[bw t_opin] < [bw u_opin]}] [expr {[bw t_iopin] < [bw u_iopin]}] [expr {[bw t_wire] < [bw u_wire]}]] {1 1 1 1}
check "A5 CONTROL a ticked label whose name has no underscore is drawn as its twin; a resistor that carries the attribute is drawn as one that does not" \
  [list [expr {[bw t_plain] == [bw u_plain]}] [expr {[bw t_res] == [bw u_res]}]] {1 1}
check "A6 the name itself is what it was: the attribute `lab`, the name the label gives its net" \
  [list [xschem getprop instance $IDX(t_user) lab] [xschem getprop instance $IDX(t_bus) lab] [xschem getprop instance $IDX(t_ipin) lab]] \
  {name1,_name2,name3 {_data[3:0]} _RESET}

## ---------------------------------------------------------------------------------------------
## E -- the exports
proc svg_of {name} { set f [file join $::S $name] ; file delete $f ; xschem print svg $f ; return [expr {[file exists $f] ? [rfile $f] : {}}] }
proc ps_of {name} { set f [file join $::S $name] ; file delete $f ; xschem print ps $f ; return [expr {[file exists $f] ? [rfile $f] : {}}] }
set svg [svg_of a.svg]
## the texts of an SVG file in their order, each with the bars written after it: a list of
## {text transform font-size {{x1 y x2 thickness} ...}}. A bar is a path with the mark of a
## bar (a flat line end, which no other line of the file has), in the page's coordinates;
## it is read back into the frame of the text before it: x along the text from its first
## letter, y under its baseline (above is negative). A bar that follows no text, or that is
## not level in its text's frame, goes to STRAY.
set STRAY {}
proc svg_texts {svg} {
  set o {} ; set cur {}
  foreach l [split $svg \n] {
    if {[regexp {^<text [^>]*font-size="([-0-9.e+]+)"[^>]*transform="([^"]*)" >(.*)</text>$} $l -> fs tr t]} {
      if {$cur ne {}} { lappend o $cur }
      set cur [list $t $tr $fs {}]
    } elseif {[regexp {^<path class="l[0-9]+" style="stroke:[^;]*;stroke-width:([-0-9.e+]+);stroke-linecap:butt;" d="M([-0-9.e+]+) ([-0-9.e+]+)L([-0-9.e+]+) ([-0-9.e+]+)"/>$} $l -> lw X1 Y1 X2 Y2]} {
      if {$cur ne {} && [regexp {translate\(([-0-9.e+]+), ([-0-9.e+]+)\)( rotate\(270\))?} [lindex $cur 1] -> tx ty turned]} {
        if {$turned eq {}} { set x1 [expr {$X1 - $tx}] ; set y1 [expr {$Y1 - $ty}] ; set x2 [expr {$X2 - $tx}] ; set y2 [expr {$Y2 - $ty}] } \
        else { set x1 [expr {$ty - $Y1}] ; set y1 [expr {$X1 - $tx}] ; set x2 [expr {$ty - $Y2}] ; set y2 [expr {$X2 - $tx}] }
        if {abs($y1 - $y2) < 1e-6} { lset cur 3 [concat [lindex $cur 3] [list [list [expr {round($x1 * 1000) / 1000.0}] $y1 [expr {round($x2 * 1000) / 1000.0}] $lw]]] } else { lappend ::STRAY $l }
      } else { lappend ::STRAY $l }
    } elseif {$cur ne {}} { lappend o $cur ; set cur {} }
  }
  if {$cur ne {}} { lappend o $cur }
  return $o
}
## the bars of every text spelled `txt`: one entry per such text
proc bars_of {T txt} { set o {} ; foreach e $T { if {[lindex $e 0] eq $txt} { lappend o [lindex $e 3] } } ; return $o }
set T [svg_texts $svg]
## the ticked texts of the sheet: the user's, the bus, three spellings of true on `_data`, three
## pins, the wire label, the sheet's own text. `plain` has no bar, the resistor has none.
set nticked 0 ; foreach {tag sym lab attr} $LAB { if {[string match t_* $tag] && [string index $lab 0] eq {_} || $tag eq {t_user}} { incr nticked } }
incr nticked ;# the sheet's own text
set nbar 0 ; foreach e $T { incr nbar [llength [lindex $e 3]] }
check "E0 SVG: the bar is never left to the program that shows the file: no decoration, no span inside a text" [regexp -all {overline|tspan} $svg] 0
## With a display or without one the font is measured (a session with no display keeps a
## cairo context in memory for its measures), and the bar is a path of the file's own.
set bu [bars_of $T {name1,name2,name3}]
ccheck "E1 SVG: the user's example is written without the second member's underscore, and ONE bar follows it that begins after the first member; the twin with no tick is written as typed, with no bar" \
  [list [llength $bu] [llength [lindex $bu 0]] [expr {[llength [lindex $bu 0]] && [lindex $bu 0 0 0] > 1 && [lindex $bu 0 0 2] > [lindex $bu 0 0 0]}] [bars_of $T {name1,_name2,name3}]] {1 1 1 {{}}}
set bb [bars_of $T {data[3:0]}] ; set b1 [bars_of $T data]
ccheck "E2 SVG: the bar of `_data\[3:0\]` begins at the text's first letter and ends where the bar of `_data` alone ends: before the range" \
  [list [llength $bb] [llength [lindex $bb 0]] [expr {[llength [lindex $bb 0]] && abs([lindex $bb 0 0 0]) < 0.02}] [llength $b1] [expr {[llength [lindex $bb 0]] && [llength [lindex $b1 0]] && abs([lindex $bb 0 0 2] - [lindex $b1 0 0 2]) < 0.02}] [bars_of $T {_data[3:0]}]] {1 1 1 3 1 {{}}}
set got {} ; set exp {}
foreach {t n} {RESET 1 READY 1 SDATA 1 write 1 free,text 1} { lappend got $t [llength [bars_of $T $t]] [llength [lindex [bars_of $T $t] 0]] ; lappend exp $t 1 $n }
foreach t {_RESET _READY _SDATA _write _free,text} { lappend got $t [bars_of $T $t] ; lappend exp $t {{}} }
ccheck "E3 SVG: the pins, the other label and the sheet's own text each carry one bar; every text with no tick is as typed, with none" $got $exp
set bad {}
foreach e $T { lassign $e t tr fs bars ; foreach bar $bars { lassign $bar x1 y x2 lw
  if {!($y < -0.6 * $fs && $y > -1.1 * $fs && $lw > 0.04 * $fs && $lw < 0.13 * $fs && $x2 > $x1)} { lappend bad [list $t $fs $bar] } } }
ccheck "E4 SVG: as many bars as ticked names that begin with an underscore; each lies above its text's baseline by about the capitals' height and less than the font's size, whatever the size of the letters in the export (the font's own measures, not the window's pixels), and is thin; none stands without its text" \
  [list [expr {$nbar == $nticked}] [expr {$nbar > 0}] $bad $STRAY] {1 1 {} {}}
set ps [ps_of a.ps]
check "E5 PostScript: the bar is a line the printer measures in its own font: the width of the text before the name, then the width of the name; none where no tick is" \
  [list [regexp {\(name1,\) SW pop 1 index MT \(name2\) SW pop 0 rlineto pop} $ps] \
        [regexp {\(\) SW pop 1 index MT \(data\) SW pop 0 rlineto pop} $ps] \
        [regexp {\(\) SW pop 1 index MT \(RESET\) SW pop 0 rlineto pop} $ps] \
        [regexp -all {rlineto} $ps] \
        [regexp {\(name1,_name2,name3\)} $ps] [regexp {\(_data\[3:0\]\)} $ps] [regexp {\(name1,name2,name3\)} $ps]] \
  [list 1 1 1 $nticked 1 1 1]
## each bar's own numbers: the height it is lifted by above the text's line and its
## thickness, against the size of the font the text before it was set in
set psb {} ; set cur {} ; set lift {}
foreach l [split $ps \n] {
  if {[regexp {^([-0-9.e+]+) SCF$} $l -> v]} { set cur $v ; continue }
  if {[regexp {^4 1 roll pop pop pop ([-0-9.e+]+) add$} $l -> v]} { set lift $v ; continue }
  if {[regexp {^([-0-9.e+]+) setlinewidth 0 setlinecap S GR$} $l -> v]} {
    if {$cur eq {} || $lift eq {} || $cur <= 0} { lappend psb [list nosize $cur $lift $v] } \
    elseif {!($lift > 0.05 * $cur && $lift < 0.25 * $cur && $v > 0.04 * $cur && $v < 0.13 * $cur)} { lappend psb [list $cur $lift $v] } \
    else { lappend psb ok }
    set lift {}
  }
}
check "E10 PostScript: every bar is lifted above its text's line by a part of the font's size (between a twentieth and a quarter of it, upward) and is thin against it" \
  [list [llength $psb] [lsort -unique $psb]] [list $nticked ok]
## the vector font: ONE label on a sheet, exported with the tick and without. A segment of
## the vector font is a path `M x y L x y`; the bar is the longest level one and the topmost.
proc segs_svg {svg} {
  set o {}
  foreach {m x1 y1 x2 y2} [regexp -all -inline {<path[^>]* d="M([-0-9.e+]+) ([-0-9.e+]+)L([-0-9.e+]+) ([-0-9.e+]+)"} $svg] { lappend o [list $x1 $y1 $x2 $y2] }
  return $o
}
proc level_longest {segs} {
  set best 0 ; set by {} ; set top {}
  foreach s $segs {
    lassign $s x1 y1 x2 y2
    if {$top eq {} || $y1 < $top} { set top $y1 } ; if {$y2 < $top} { set top $y2 }
    if {abs($y1 - $y2) > 1e-6} continue
    set l [expr {abs($x2 - $x1)}] ; if {$l > $best} { set best $l ; set by $y1 }
  }
  return [list $best $by $top]
}
## The view is taken one step out of the fit: these rows read the bar against the letters.
## At the fit of a sheet that holds one short label and nothing else, the letters' own box
## fills the view and a stroke above it may lie outside.
proc one_label {attr} {
  wfile [file join $::S v.sch] "$::head\nC {lab_pin.sym} 0 0 0 0 {name=l1 lab=_HHH$attr}"
  xschem load [file join $::S v.sch] ; xschem zoom_out ; settle
}
xschem set text_svg 0
one_label { overbar=true} ; set vt [segs_svg [svg_of vt.svg]]
one_label {}              ; set vu [segs_svg [svg_of vu.svg]]
xschem set text_svg 1
lassign [level_longest $vt] lt yt topt
lassign [level_longest $vu] lu yu topu
check "E6 SVG in the vector font: the ticked label has a level stroke as long as its three letters, at the top of the text, where the twin's longest level stroke is one letter wide (its underscore)" \
  [list [expr {[llength $vt] > 3}] [expr {[llength $vu] > 3}] [expr {$lu > 0 && $lt > 2.2 * $lu}] [expr {$yt == $topt}] [expr {$yu > $topu}]] {1 1 1 1 1}
## the bar and the letters under it: the strokes of the file less the bar itself. The top of
## a capital and of an ascender is the letters' topmost point; the bar lies above it by a
## part of the capitals' height, never on it
proc vec_clear {segs} {
  lassign [level_longest $segs] l yb top
  set ys {}
  foreach s $segs { lassign $s x1 y1 x2 y2 ; if {abs($y1 - $yb) < 1e-6 && abs($y2 - $yb) < 1e-6} continue ; lappend ys $y1 $y2 }
  if {![llength $ys]} { return {} }
  set ltop [tcl::mathfunc::min {*}$ys] ; set lbot [tcl::mathfunc::max {*}$ys]
  return [list [expr {$yb == $top}] [expr {($ltop - $yb) / double($lbot - $ltop)}]]
}
proc one_named {name attr} {
  wfile [file join $::S v.sch] "$::head\nC {lab_pin.sym} 0 0 0 0 {name=l1 lab=$name$attr}"
  xschem load [file join $::S v.sch] ; xschem zoom_out ; settle
}
xschem set text_svg 0
one_named _dfl { overbar=true} ; set va [segs_svg [svg_of va.svg]]
xschem set text_svg 1
set got {} ; foreach v [list $vt $va] { lassign [vec_clear $v] top part ; lappend got [list $top [expr {$part ne {} && $part > 0.12 && $part < 0.45 ? 1 : $part}]] }
check "E6b SVG in the vector font: the bar stands clear of the capitals (`HHH`) and of the ascenders (`dfl`): above their tops by a part of their height (more than an eighth, less than a half), the topmost stroke of the label" $got {{1 1} {1 1}}

## ---------------------------------------------------------------------------------------------
## N -- the netlist. One sheet, with every label and pin ticked and then with no tick at all
## (the same file name in the same folder, so that the two netlists name the same cell).
set NET "$head
N 100 -100 100 -60 {lab=x}
N 100 0 100 40 {lab=x}
N 300 -100 300 -60 {lab=x}
N 300 0 300 40 {lab=x}
C {res.sym} 100 -30 0 0 {name=R1 value=1k}
C {res.sym} 300 -30 0 0 {name=R2 value=2k}
C {ipin.sym} 100 -100 0 0 {name=p1 lab=_RESET@OB@}
C {opin.sym} 100 40 0 0 {name=p2 lab=_READY@OB@}
C {iopin.sym} 300 -100 0 0 {name=p3 lab=_SDATA@OB@}
C {lab_pin.sym} 300 40 0 0 {name=l1 lab=_en,_wr@OB@}"
file mkdir [file join $S net]
proc netlists {ob} {
  wfile [file join $::S net n.sch] [string map [list @OB@ $ob] $::NET]
  xschem load [file join $::S net n.sch] ; settle
  return [netlists_here net]
}
## every netlist of the sheet that is up, as {netlister text ...}, written under the folder `sub`
proc netlists_here {sub} {
  set o {}
  foreach t {spice verilog vhdl tedax spectre} {
    set d [file join $::S $sub out_$t] ; file delete -force $d ; file mkdir $d
    set ::netlist_dir $d
    if {[catch {xschem set netlist_type $t ; xschem netlist} e]} { lappend o $t [list ERROR $e] ; continue }
    set fs [lsort [glob -nocomplain -directory $d *]]
    set txt {} ; foreach f $fs { append txt "== [file tail $f]\n[rfile $f]" }
    lappend o $t $txt
  }
  catch {xschem set netlist_type spice}
  return $o
}
set NT [netlists { overbar=true}]
set NU [netlists {}]
set same {} ; set sized {} ; set named {}
foreach t {spice verilog vhdl tedax spectre} {
  lappend same [expr {[dict get $NT $t] eq [dict get $NU $t]}]
  lappend sized [expr {[string length [dict get $NU $t]] > 60}]
  lappend named [expr {[string first RESET [dict get $NT $t]] >= 0}]
}
check "N1 every netlist of the sheet with its labels and pins ticked is, byte for byte, the netlist of the sheet with no tick (spice, verilog, vhdl, tedax, spectre)" $same {1 1 1 1 1}
check "N2 CONTROL each of those netlists is there and names the pin (so N1 compared something)" [list $sized $named] {{1 1 1 1 1} {1 1 1 1 1}}
check "N3 the ticked sheet's spice netlist holds the names with their underscores and nothing of the attribute" \
  [list [regexp {_RESET} [dict get $NT spice]] [regexp {_SDATA} [dict get $NT spice]] [regexp -nocase {overbar *=} [dict get $NT spice]]] {1 1 0}

## ---------------------------------------------------------------------------------------------
## Y -- the symbol made from a sheet. The block: two inputs (one ticked), two outputs (one
## ticked), an inout (ticked).
set BLK "$head
C {ipin.sym} 0 0 0 0 {name=p1 lab=_RSTN@OB@}
C {ipin.sym} 0 40 0 0 {name=p2 lab=CLK}
C {opin.sym} 200 0 0 0 {name=p3 lab=_BUSY@OB@}
C {opin.sym} 200 40 0 0 {name=p4 lab=DONE}
C {iopin.sym} 200 80 0 0 {name=p5 lab=_SDA@OB@}"
proc tline {sym name} { foreach l [split $sym \n] { if {[string match "T \{$name\} *" $l]} { return [lindex $l end] } } ; return MISSING }
## a pin's record is read whole: a form writes the attribute on a line of its own
proc bline {sym name} { foreach r [sch_text_records $sym] { if {[regexp "^B 5 \[^\n\]*\{name=$name\[ \n\}\]" $r]} { return [regexp {[ \n]overbar="?true} $r] } } ; return MISSING }
foreach {dir ob} {yt { overbar=true} yu {}} {
  file mkdir [file join $S $dir]
  wfile [file join $S $dir blk.sch] [string map [list @OB@ $ob] $BLK]
}
set rc [catch {make_symbol [file join $S yt blk.sch] yes} e] ; set symt {} ; catch {set symt [rfile [file join $S yt blk.sym]]}
set rcu [catch {make_symbol [file join $S yu blk.sch] yes} e] ; set symu {} ; catch {set symu [rfile [file join $S yu blk.sym]]}
check "Y1 Make symbol from schematic: the text that shows a ticked pin's name carries the tick, the text of a pin with no tick does not" \
  [list $rc [tline $symt _RSTN] [tline $symt CLK] [tline $symt _BUSY] [tline $symt DONE] [tline $symt _SDA]] \
  {0 overbar=true {} overbar=true {} overbar=true}
check "Y2 the symbol's pin keeps the attribute beside its name, as it keeps a pin's other attributes; a sheet with no tick gives a symbol with no word of it" \
  [list [bline $symt _RSTN] [bline $symt CLK] [bline $symt _SDA] $rcu [regexp -nocase {overbar *=} $symu] [tline $symu _RSTN]] {1 0 1 0 0 {}}
## pins added to a symbol that is there (Symbol > Make symbol ..., `modify`)
wfile [file join $S yt blk2.sch] "[string map [list @OB@ { overbar=true}] $BLK]\nC {ipin.sym} 0 80 0 0 {name=p6 lab=_NEW overbar=true}\nC {ipin.sym} 0 120 0 0 {name=p7 lab=_OLD}"
file copy -force [file join $S yt blk.sym] [file join $S yt blk2.sym]
catch {modify_symbol_pins [file join $S yt blk2.sch] [file join $S yt blk2.sym]} e
set sym2 [rfile [file join $S yt blk2.sym]]
check "Y3 the pins added to a symbol that is there: the text and the pin of a ticked pin carry the tick, those of the other new pin do not" \
  [list [tline $sym2 _NEW] [bline $sym2 _NEW] [tline $sym2 _OLD] [bline $sym2 _OLD]] {overbar=true 1 {} 0}
## the symbol with the sheet inside it (LCC)
file mkdir [file join $S yl]
wfile [file join $S yl blk.sch] [string map [list @OB@ { overbar=true}] $BLK]
catch {make_symbol_lcc [file join $S yl blk.sch]} e
set syml {} ; catch {set syml [rfile [file join $S yl blk.sym]]}
check "Y4 the symbol that carries its sheet (make_symbol_lcc): the same" \
  [list [tline $syml _RSTN] [tline $syml CLK] [tline $syml _SDA]] {overbar=true {} overbar=true}
## symbol pins from the selected pins of the sheet (the key Alt-h): what it hands to the paste
xschem load [file join $S yt blk.sch] ; settle
xschem select_all
set clip {}
if {![catch {schpins_to_sympins} e]} { catch {set clip [rfile [file join $::USER_CONF_DIR .clipboard.sch]]} }
catch {xschem abort_operation} ; catch {xschem unselect_all} ; catch {xschem set_modify 0}
check "Y5 symbol pins made from the sheet's selected pins: the same" \
  [list [tline $clip _RSTN] [tline $clip CLK] [tline $clip _BUSY] [bline $clip _RSTN] [bline $clip CLK]] {overbar=true {} overbar=true 1 0}
## the same with the tick given to a pin by a command: the attribute then stands on a line
## of its own in the pin's record, and the record is read whole
xschem load [file join $S yu blk.sch] ; settle
xschem setprop instance 0 overbar true ; xschem setprop instance 2 overbar true
xschem saveas [file join $S y5b.sch] schematic ; settle
set rec5 [rfile [file join $S y5b.sch]]
xschem select_all
set clip {}
if {![catch {schpins_to_sympins} e]} { catch {set clip [rfile [file join $::USER_CONF_DIR .clipboard.sch]]} }
catch {xschem abort_operation} ; catch {xschem unselect_all} ; catch {xschem set_modify 0}
check "Y5b symbol pins made from pins whose tick stands on a line of its own in the record (a tick set by a command): the tick is carried all the same, and the pins with none get none" \
  [list [regexp {lab=_RSTN\noverbar=true\}} $rec5] [tline $clip _RSTN] [tline $clip CLK] [tline $clip _BUSY] [tline $clip DONE] [bline $clip _RSTN] [bline $clip CLK] [bline $clip _BUSY]] {1 overbar=true {} overbar=true {} 1 0 1}
## an instance of the block on a sheet, beside one of the twin block made with no tick
wfile [file join $S top.sch] "$head\nC {[file join $S yt blk.sym]} 0 0 0 0 {name=x1}\nC {[file join $S yu blk.sym]} 600 0 0 0 {name=x2}"
xschem load [file join $S top.sch] ; settle
## the PostScript of a view names each bar by its text (see E5), with a display or without
proc ps_bar {ps name} { return [regexp "\\(\\) SW pop 1 index MT \\($name\\) SW pop 0 rlineto pop" $ps] }
proc ps_text {ps t} { return [expr {[string first "($t)" $ps] >= 0}] }
set ps [ps_of top.ps]
check "Y6 an instance of the block shows the ticked pins' names with the bar and the others as they are; the twin block shows the underscores and no bar (PostScript)" \
  [list [ps_bar $ps RSTN] [ps_bar $ps BUSY] [ps_bar $ps SDA] [ps_text $ps CLK] [ps_bar $ps CLK] [ps_text $ps _RSTN] [ps_text $ps _BUSY] [regexp -all {rlineto} $ps]] {1 1 1 1 0 1 1 3}
set T [svg_texts [svg_of top.svg]]
ccheck "Y6b the same in the SVG file: one bar after each ticked pin's name, none after the others" \
  [list [llength [lindex [bars_of $T RSTN] 0]] [llength [lindex [bars_of $T BUSY] 0]] [llength [lindex [bars_of $T SDA] 0]] [bars_of $T CLK] [bars_of $T _RSTN]] \
  {1 1 1 {{} {}} {{}}}
## a pin that owns its name (the name drawn from the pin's own attributes)
set OWN "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nE {}
L 4 -40 0 -20 0 {}\nL 4 -20 -20 20 -20 {}\nL 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}
B 5 -42.5 -2.5 -37.5 2.5 {name=_CSN dir=in show_pinname=true name_dx=25 name_dy=-5 name_size=0.2@OB@}"
wfile [file join $S own_t.sym] [string map [list @OB@ { overbar=true}] $OWN]
wfile [file join $S own_u.sym] [string map [list @OB@ {}] $OWN]
wfile [file join $S top2.sch] "$head\nC {[file join $S own_t.sym]} 0 0 0 0 {name=x1}\nC {[file join $S own_u.sym]} 300 0 0 0 {name=x2}"
xschem load [file join $S top2.sch] ; settle
set ps [ps_of top2.ps]
check "Y7 a symbol pin that owns its name and carries the attribute shows the bar on an instance; its twin shows the underscore and no bar" \
  [list [ps_bar $ps CSN] [ps_text $ps _CSN] [regexp -all {rlineto} $ps]] {1 1 1}
## the same in the SVG file, with the symbols that also hold a text of their own
set OWN2 "$OWN\nT {@name} -15 -35 0 0 0.2 0.2 {}"
wfile [file join $S own2_t.sym] [string map [list @OB@ { overbar=true}] $OWN2]
wfile [file join $S own2_u.sym] [string map [list @OB@ {}] $OWN2]
wfile [file join $S top3.sch] "$head\nC {[file join $S own2_t.sym]} 0 0 0 0 {name=x1}\nC {[file join $S own2_u.sym]} 300 0 0 0 {name=x2}"
xschem load [file join $S top3.sch] ; settle
set T [svg_texts [svg_of top3.svg]]
ccheck "Y7b SVG: the name a symbol pin owns is followed by ONE bar where the pin carries the attribute; the twin's name is written with its underscore and no bar" \
  [list [llength [bars_of $T CSN]] [llength [lindex [bars_of $T CSN] 0]] [bars_of $T _CSN]] {1 1 {{}}}
## a pin made in a symbol's own sheet by the command the session log writes for one: the
## word `overbar` after the others gives it the tick, and the pin's name is drawn with the bar
set SYM0 "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {type=subcircuit\nformat=\"@name @pinlist @symname\"\ntemplate=\"name=x1\"}\nV {}\nS {}\nE {}
L 4 -20 -20 20 -20 {}\nL 4 -20 20 20 20 {}\nL 4 -20 -20 -20 20 {}\nL 4 20 -20 20 20 {}"
wfile [file join $S ys.sym] $SYM0
xschem load [file join $S ys.sym] ; settle
set rc1 [catch {xschem add_symbol_pin -40 0 _CSN in 0 1 selected overbar} e1]
set rc2 [catch {xschem add_symbol_pin -40 20 _WRN in 0 1 selected} e2]
xschem unselect_all   ;# an export with a selection up writes the selection only
set ps [ps_of ys.ps]
xschem saveas [file join $S ys2.sym] symbol ; settle
set sy [rfile [file join $S ys2.sym]]
check "Y9 a symbol's own sheet: `add_symbol_pin ... overbar` makes a pin that carries the attribute and whose name is drawn with the bar; the same command without the word makes a pin with neither" \
  [list $rc1 $rc2 [bline $sy _CSN] [bline $sy _WRN] [ps_bar $ps CSN] [ps_text $ps _WRN] [regexp -all {rlineto} $ps]] {0 0 1 0 1 1 1}
xschem set_modify 0

## the form of a symbol's own pin (the key q on the pin): its fields, and what its box does
proc visible_toks {schema} { set t {} ; foreach row $schema { if {!([dict exists $row hide] && [dict get $row hide])} { lappend t [dict get $row tok] } } ; return $t }
proc hidden_toks {schema} { set t {} ; foreach row $schema { if {[dict exists $row hide] && [dict get $row hide]} { lappend t [dict get $row tok] } } ; return $t }
set sp [slickprop::gfx_schema pin] ; set sn [slickprop::gfx_schema pinname]
set orow {} ; foreach row $sp { if {[dict get $row tok] eq {overbar}} { set orow $row } }
check "Y10 the form of a symbol's pin has the box `Overbar` after `Show name`; the form of the pin's name text shows no such box and keeps the attribute as it finds it" \
  [list [visible_toks $sp] [expr {$orow ne {} && [dict exists $orow label] ? [list [dict get $orow label] [dict get $orow widget]] : {no such row}}] [expr {{overbar} in [visible_toks $sn]}] [expr {{overbar} in [hidden_toks $sn]}]] \
  {{name dir show_pinname overbar} {Overbar bool} 0 1}
## the form's own road: the pin's attributes into the form, the box set, the form's answer
## given to the pins selected. `tick` 1 or 0; out: the attributes as the form wrote them
proc pin_form_tick {n tick} {
  if {$n < 0 || $n >= [xschem get rects 5]} { return {{no such pin} {}} }
  xschem unselect_all ; xschem select rect 5 $n
  set p0 [xschem getprop rect 5 $n]
  gfxform::init $p0 pin
  set was [expr {[info exists gfxform::chk(overbar)] ? $gfxform::chk(overbar) : {no box}}]
  set gfxform::chk(overbar) $tick
  set p1 [slickprop::schema_assemble $gfxform::schema $p0 [gfxform::desired] [slickprop::schema_extra $gfxform::schema $p0]]
  xschem apply_pin_prop $p1
  xschem unselect_all
  return [list $was $p1]
}
proc pin_named {name} { for {set i 0} {$i < [xschem get rects 5]} {incr i} { if {[xschem getprop rect 5 $i name] eq $name} { return $i } } ; return -1 }
## a pin that owns its name
wfile [file join $S y11.sym] $SYM0
xschem load [file join $S y11.sym] ; settle
xschem add_symbol_pin -40 0 _CSN in 0 1 selected
xschem unselect_all ; xschem set_modify 0
lassign [pin_form_tick 0 1] was0 wrote
set on {} ; catch {set on [xschem getprop rect 5 0 overbar]} ; set bar1 [ps_bar [ps_of y11a.ps] CSN]
xschem undo
set back [list [xschem get rects 5]] ; catch {lappend back [xschem getprop rect 5 0 name] [xschem getprop rect 5 0 overbar]} ; set bar2 [ps_bar [ps_of y11b.ps] CSN]
lassign [pin_form_tick 0 1] w1 x ; lassign [pin_form_tick 0 0] w2 x
check "Y11 a pin that owns its name: the box comes up empty; ticked, the pin carries the attribute and its name is drawn under the bar; ONE undo takes the tick off and leaves the pin; the box comes up ticked then, and taken off it leaves no word of the attribute" \
  [list $was0 $on $bar1 $back $bar2 $w1 $w2 [expr {[xschem get rects 5] ? [regexp -nocase {overbar} [xschem getprop rect 5 0]] : {no pin}}]] {0 true 1 {1 _CSN {}} 0 0 1 0}
xschem set_modify 0
## a pin whose name is a text of the symbol (a symbol made from a sheet): the text of that
## name takes the tick with the pin, and gives it back with it
file copy -force [file join $S yu blk.sym] [file join $S y12.sym]
xschem load [file join $S y12.sym] ; settle
proc sym_now {tag} { xschem saveas [file join $::S y12_$tag.sym] symbol ; settle ; return [rfile [file join $::S y12_$tag.sym]] }
set pr [pin_named _RSTN]
pin_form_tick $pr 1 ; set a [sym_now a]
xschem undo ; set b [sym_now b]
pin_form_tick $pr 1 ; pin_form_tick $pr 0 ; set c [sym_now c]
## an edit of the pin that leaves the box alone: the direction
xschem unselect_all ; xschem select rect 5 $pr
xschem apply_pin_prop [string map {dir=in dir=out} [xschem getprop rect 5 $pr]] ; xschem unselect_all ; set d [sym_now d]
check "Y12 a pin whose name is a text of the symbol: ticked in the pin's form, the pin AND the text of its name carry the tick and no other text does; ONE undo takes both off; taken off in the form, both are off; an edit that leaves the box alone (the direction) touches no text" \
  [list [expr {$pr >= 0}] [bline $a _RSTN] [tline $a _RSTN] [tline $a CLK] [tline $a _BUSY] [bline $b _RSTN] [tline $b _RSTN] [bline $c _RSTN] [tline $c _RSTN] [regexp {name=_RSTN dir=out} $d] [tline $d _RSTN]] \
  {1 1 overbar=true {} {} 0 {} 0 {} 1 {}}
xschem set_modify 0
## Modify (the pins added to a symbol that is there) leaves the pins the symbol has as they
## are, and says where the tick of a pin differs between the sheet and the symbol
proc modify_says {sch sym} {
  set before [rfile $sym] ; set ::modify_overbar_said {NOT SET}
  catch {modify_symbol_pins $sch $sym}
  set said $::modify_overbar_said
  set o {} ; foreach w {_RSTN _BUSY _SDA CLK DONE} { lappend o [expr {[regexp "\\m$w\\M" $said] ? 1 : 0}] }
  return [list $o [regexp {the box Overbar of those pins in the symbol \(the key q on each pin\)} $said] [regexp {the box Overbar of that pin in the symbol \(the key q on the pin\)} $said] [regexp {answer Replace} $said] [expr {[rfile $sym] eq $before}]]
}
file mkdir [file join $S ym]
file copy -force [file join $S yu blk.sym] [file join $S ym a.sym] ; file copy -force [file join $S yt blk.sch] [file join $S ym a.sch]
file copy -force [file join $S yt blk.sym] [file join $S ym b.sym] ; file copy -force [file join $S yu blk.sch] [file join $S ym b.sch]
file copy -force [file join $S yt blk.sym] [file join $S ym c.sym] ; file copy -force [file join $S yt blk.sch] [file join $S ym c.sch]
## a symbol whose pins carry the tick on a line of their own, as a form writes an attribute
set own [string map [list " overbar=true\}" "\noverbar=true\}"] [rfile [file join $S yt blk.sym]]]
wfile [file join $S ym d.sym] [string trimright $own \n] ; file copy -force [file join $S yt blk.sch] [file join $S ym d.sch]
## a symbol in which ONE pin differs from the sheet: the tick of _BUSY taken off, from the
## pin and from the text that shows its name
set onep [rfile [file join $S yt blk.sym]]
set nsub [regsub -all {(\{name=_BUSY[^\}]*?)[ \n]overbar=true} $onep {\1} onep]
incr nsub [regsub -all {(T \{_BUSY\} [^\n]*\{[^\}]*?) ?overbar=true} $onep {\1} onep]
wfile [file join $S ym e.sym] [string trimright $onep \n] ; file copy -force [file join $S yt blk.sch] [file join $S ym e.sch]
set ma [modify_says [file join $S ym a.sch] [file join $S ym a.sym]]
set mb [modify_says [file join $S ym b.sch] [file join $S ym b.sym]]
set me [modify_says [file join $S ym e.sch] [file join $S ym e.sym]]
catch {modify_symbol_pins [file join $S ym c.sch] [file join $S ym c.sym]} ; set mc $::modify_overbar_said
catch {modify_symbol_pins [file join $S ym d.sch] [file join $S ym d.sym]} ; set md $::modify_overbar_said
set dsym [rfile [file join $S ym d.sym]]
check "Y13 Modify, where the sheet's pins are ticked and the symbol's are not, and the other way round: the symbol is left as it is, and ONE sentence names the three pins that differ (not the two that agree) and both cures: the box `Overbar` of those pins in the symbol, or the answer Replace" \
  [list $ma $mb] {{{1 1 1 0 0} 1 0 1 1} {{1 1 1 0 0} 1 0 1 1}}
check "Y13c Modify where ONE pin differs: the sentence names that pin alone and says `that pin` (CONTROL the fixture's symbol lost one tick)" \
  [list $me $nsub] {{{0 1 0 0 0} 0 1 1 1} 2}
check "Y13b Modify where sheet and symbol agree says nothing of it, also where the symbol's pins carry the tick on a line of their own (CONTROL that symbol does); no pin is added twice" \
  [list $mc $md [regexp {dir=in\noverbar=true\}} $dsym] [regexp -all {name=_RSTN} $dsym] [regexp -all {\{_RSTN\}} $dsym]] {{} {} 1 1 1}

## the netlists of a sheet that holds the block. The symbol's pin keeps the attribute beside
## its name (Y2), and no netlister may read it: the same top sheet, the same folder, the block
## made once from the ticked sheet and once from the sheet with no tick.
file mkdir [file join $S nb]
proc block_netlists {ob} {
  wfile [file join $::S nb blk.sch] [string map [list @OB@ $ob] $::BLK]
  file delete [file join $::S nb blk.sym]
  catch {make_symbol [file join $::S nb blk.sch] yes}
  wfile [file join $::S nb top.sch] "$::head\nC {[file join $::S nb blk.sym]} 0 0 0 0 {name=x1}"
  xschem clear force
  xschem load [file join $::S nb top.sch] ; settle
  set seen {} ; catch {set seen [xschem getprop instance_pin x1 _RSTN overbar]}
  return [list $seen [netlists_here nb]]
}
lassign [block_netlists { overbar=true}] seent BT
lassign [block_netlists {}] seenu BU
set same {} ; set named {}
foreach t {spice verilog vhdl tedax spectre} {
  lappend same [expr {[dict get $BT $t] eq [dict get $BU $t]}]
  lappend named [expr {[string first _RSTN [dict get $BT $t]] >= 0}]
}
check "Y8 a sheet that holds the block: every netlist with the block made from the ticked sheet is, byte for byte, the one with the block made from the sheet with no tick; CONTROL the instance's pin did carry the attribute in the one and not in the other, and each netlist names the pin" \
  [list $same $seent $seenu $named] {{1 1 1 1 1} true {} {1 1 1 1 1}}

## ---------------------------------------------------------------------------------------------
## Z -- the fit and the zoom. A sheet whose outermost thing on each of its four sides is a
## ticked name. The strip that a barred name's box holds above the bar is a size in pixels,
## another one in sheet units at every zoom: the extent of the sheet is taken without it, and
## a zoom moves that strip alone. The name itself is measured when an instance is, as the name
## of a label with no tick, and never by a zoom.
set zf $head
foreach {nm x y rot flip} {za 0 0 0 0  zb 300 0 0 1  zc 150 -100 1 0  zd 150 100 3 0} {
  append zf "\nC {lab_pin.sym} $x $y $rot $flip {name=$nm lab=_RESETQ_LONG_NAME overbar=true}"
}
wfile [file join $S z.sch] $zf
proc zview {} { return [format "%.4f %.4f %.6f" [xschem get xorigin] [xschem get yorigin] [xschem get zoom]] }
proc zsteps {cmd n} { for {set i 0} {$i < $n} {incr i} { xschem $cmd } ; settle }
proc zfit {} { xschem zoom_full ; settle ; return [zview] }
## the box an instance keeps, and the box the wiring code reads
proc zbox {nm} { return [lrange [split [lindex [split [xschem instance_bbox $nm] "\n"] 0]] 1 4] }
proc zwire {nm} { return [lrange [split [xschem instance_bbox $nm wiring]] 1 4] }
## of the four labels: the side of the kept box that holds the strip (the low y of a level
## label, the low x of one turned by a quarter), and the three other sides
proc zstrip {} { set o {} ; foreach {nm k} {za 1 zb 1 zc 0 zd 0} { lappend o [lindex [zbox $nm] $k] } ; return $o }
proc zrest {} { set o {} ; foreach {nm k} {za 1 zb 1 zc 0 zd 0} { lappend o [lreplace [zbox $nm] $k $k] } ; return $o }
proc zwires {} { set o {} ; foreach nm {za zb zc zd} { lappend o [zwire $nm] } ; return $o }
## a second sheet, on which the STRIP itself is the sheet's edge: a level ticked label at the
## top of a sheet that is taller than wide, and one turned by a quarter at its left
wfile [file join $S zt.sch] "$head\nC {lab_pin.sym} 0 0 0 0 {name=zt lab=_RESETQ_LONG_NAME overbar=true}\nC {lab_pin.sym} -400 500 1 0 {name=zl lab=_RESETQ_LONG_NAME overbar=true}\nN 0 0 0 900 {lab=_RESETQ_LONG_NAME}"
## the fit after the load, again, after twenty steps out (twice), after ten steps in (twice):
## the six views, how many different files the SVG and the PostScript of the fitted sheet
## were, and whether the steps did take the zoom far from the fit, both ways
proc zhistory {name} {
  xschem load [file join $::S $name.sch] ; settle
  set v [list [zfit]] ; set sv [list [svg_of ${name}0.svg]] ; set ps [list [ps_of ${name}0.ps]]
  lappend v [zfit]
  zsteps zoom_out 20 ; set far [xschem get zoom]
  lappend v [zfit] ; lappend sv [svg_of ${name}1.svg] ; lappend ps [ps_of ${name}1.ps]
  lappend v [zfit]
  zsteps zoom_in 10 ; set near [xschem get zoom]
  lappend v [zfit] ; lappend sv [svg_of ${name}2.svg] ; lappend ps [ps_of ${name}2.ps]
  lappend v [zfit]
  set z [lindex [lindex $v 0] 2]
  return [list [list [llength [lsort -unique $v]] [llength $v] [expr {$far > 5 * $z}] [expr {$near < $z / 5}]] \
    [list [llength [lsort -unique $sv]] [llength [lsort -unique $ps]] [expr {[string length [lindex $sv 0]] > 500}] [expr {[string length [lindex $ps 0]] > 500}]]]
}
lassign [zhistory zt] zv2 zx2
lassign [zhistory z] zv zx
check "Z1 Zoom full of a sheet whose four edges are ticked names gives ONE view: twice in a row, after twenty steps out, after ten steps in (CONTROL the steps did take the zoom far from the fit, both ways)" $zv {1 6 1 1}
check "Z1b the same where the strip above a bar is itself the sheet's top edge, and its left edge: ONE view" $zv2 {1 6 1 1}
check "Z2 the SVG and the PostScript of the fitted sheet have the same bytes after such a history, on both sheets (CONTROL each was written)" \
  [list $zx $zx2] {{1 1 1 1} {1 1 1 1}}
## the boxes at the fit, six steps in, then far out
set zw0 [zwires] ; set zr0 [zrest]
## is a strip there: the side of the strip of each kept box lies outside the box the wiring reads
proc zhas {} { set o 1 ; foreach {nm k} {za 1 zb 1 zc 0 zd 0} { if {!([lindex [zbox $nm] $k] < [lindex [zwire $nm] $k])} { set o 0 } } ; return $o }
zsteps zoom_in 6 ; xschem redraw ; settle
set zw1 [zwires] ; set zr1 [zrest] ; set zk1 [zstrip] ; set zh1 [zhas]
xschem update_all_sym_bboxes ; set zf1 [zstrip] ; set zr1f [zrest]
zsteps zoom_out 3 ; xschem redraw ; settle
set zw2 [zwires] ; set zr2 [zrest] ; set zk2 [zstrip] ; set zh2 [zhas]
xschem update_all_sym_bboxes ; set zf2 [zstrip]
check "Z3 the box of a ticked label that the wiring code reads is the same at two zooms: a zoom measures no name" \
  [list [expr {$zw0 eq $zw1}]] {1}
check "Z4 a zoom moves the strip of a barred name's kept box and nothing else of it: the three other sides are what they were, twice; the side of the strip is where a measure at that zoom has it, twice (CONTROL where the font is measured: a strip is there at both zooms, on each of the four labels)" \
  [list [expr {$zr0 eq $zr1}] [expr {$zr1f eq $zr2}] [expr {$zk1 eq $zf1}] [expr {$zk2 eq $zf2}] [expr {$CAIRO ? [list $zh1 $zh2] : {1 1}}]] {1 1 1 1 {1 1}}
## the undo in memory: a step holds each instance whole, with the strip of the zoom of its
## time; the draw after the undo brings the strips to the zoom as it is
xschem undo_type memory
xschem load [file join $S z.sch] ; settle ; zfit
xschem select instance za ; xschem move_objects 0 -20 ; xschem unselect_all ; settle
set zmoved [lindex [zwire za] 1]
zsteps zoom_in 5 ; xschem redraw ; settle
xschem undo ; xschem redraw ; settle
set zk [zstrip] ; set zback [lindex [zwire za] 1]
xschem update_all_sym_bboxes ; set zfr [zstrip]
check "Z5 the undo in memory: a label moved, the zoom changed, the move undone; the strip side of the four kept boxes is where a measure at this zoom has it (CONTROL the move was made and was taken back)" \
  [list [expr {$zk eq $zfr}] [expr {$zback - $zmoved == 20}]] {1 1}
xschem undo_type disk
xschem set_modify 0

## ---------------------------------------------------------------------------------------------
## Q -- the picture of a selection. `xschem print png|svg|pdf|eps` with something selected
## writes the selection alone, cut at its extent with no margin. That extent is taken without
## the strip above a bar; the cut takes the strip as it is at the picture's own zoom. Three
## ticked names whose bar is the edge of their own picture, each beside its twin 1000 units
## to the right: a label turned by a quarter, an output pin turned by a quarter, a level
## label placed upside down.
set qf $head
foreach {nm sym y rot lab} {qa lab_pin.sym 0 1 RESETQ  qb opin.sym 300 1 ACK  qc lab_pin.sym 600 2 RESETQ} {
  append qf "\nC {$sym} 0 $y $rot 0 {name=${nm}_t lab=_$lab overbar=true}\nC {$sym} 1000 $y $rot 0 {name=${nm}_u lab=$lab}"
}
## and a text of the sheet with the tick, beside its twin (the sheet's first and second text)
append qf "\nT {_NOTE} 0 900 0 0 0.4 0.4 {overbar=true}\nT {NOTE} 1000 900 0 0 0.4 0.4 {}"
wfile [file join $S q.sch] $qf
## the picture of ONE selected instance (the command takes the selection off): its file. The
## selection is counted first, as the menu's own door does (export_selection): the command
## reads the count of the selection, which a `select` by script leaves to its next reader
proc qpic {inst fmt name args} {
  set f [file join $::S $name] ; file delete $f
  xschem unselect_all ; xschem select instance $inst
  if {[xschem get lastsel] != 1} { return [file join $::S not_selected] }
  catch {xschem print $fmt $f {*}$args}
  return $f
}
## the bar of an SVG picture: is the line inside the frame, and does its outer edge lie a
## pixel or more inside it on the side of the letters' tops (the left of a turned name, the
## top of a level one); `bars n` where the file does not hold ONE bar. Along the name the
## line may end up to a pixel outside: the frame is a whole number of pixels, and the name
## under the bar ends there with it.
proc qsvgbar {f} {
  if {![file exists $f]} { return MISSING }
  set svg [rfile $f]
  if {![regexp {<svg [^>]*width="([-0-9.e+]+)" height="([-0-9.e+]+)"} $svg -> W H]} { return NOSIZE }
  set n [regexp -all -inline {stroke-width:([-0-9.e+]+);stroke-linecap:butt;" d="M([-0-9.e+]+) ([-0-9.e+]+)L([-0-9.e+]+) ([-0-9.e+]+)"} $svg]
  if {[llength $n] != 6} { return [list bars [expr {[llength $n] / 6}]] }
  lassign $n -> lw X1 Y1 X2 Y2
  if {abs($X1 - $X2) < 1e-6} {
    set in [expr {$X1 + $lw / 2.0 <= $W && min($Y1, $Y2) >= -1 && max($Y1, $Y2) <= $H + 1}] ; set edge [expr {$X1 - $lw / 2.0}]
  } else {
    set in [expr {$Y1 + $lw / 2.0 <= $H && min($X1, $X2) >= -1 && max($X1, $X2) <= $W + 1}] ; set edge [expr {$Y1 - $lw / 2.0}]
  }
  return [list $in [expr {$edge >= 1.0}]]
}
## the frame of an SVG picture and the place of its bar
proc qsvgplace {svg} {
  regexp {<svg [^>]*width="([-0-9.e+]+)" height="([-0-9.e+]+)"} $svg -> W H
  regexp {stroke-linecap:butt;" d="([^"]*)"} $svg -> d
  return [list $W $H $d]
}
## the side of the strip of the three kept boxes, and the extent of ONE selected instance
proc qstrip {} { set o {} ; foreach {nm k} {qa_t 0 qb_t 0 qc_t 1} { lappend o [lindex [zbox $nm] $k] } ; return $o }
proc qext {inst} { xschem unselect_all ; xschem select instance $inst ; set b [xschem get bbox_selected] ; xschem unselect_all ; return $b }
## is the extent of the ticked instance its twin's, 1000 units to the left (to a hundredth)
proc qtwin {nm} {
  lassign [qext ${nm}_t] a1 b1 a2 b2 ; lassign [qext ${nm}_u] c1 d1 c2 d2
  return [expr {abs($a1 + 1000 - $c1) < 0.01 && abs($b1 - $d1) < 0.01 && abs($a2 + 1000 - $c2) < 0.01 && abs($b2 - $d2) < 0.01}]
}
## the pictures of the three ticked names in one format as loaded, after twenty steps out and
## after ten steps in: for each name, how many different files; with `place` how many
## different frames and places of the bar (an SVG file)
proc qhistory {fmt {place 0}} {
  xschem load [file join $::S q.sch] ; settle
  foreach nm {qa qb qc} { set seen($nm) {} }
  foreach {h cmd n} {load zoom_in 0 out zoom_out 20 in zoom_in 10} {
    zsteps $cmd $n ; xschem redraw ; settle
    foreach nm {qa qb qc} {
      set f [qpic ${nm}_t $fmt qh_${nm}_$h.$fmt]
      set b [expr {[file exists $f] ? [rfile $f] : "MISSING $h"}]
      if {$place && [file exists $f]} { set b [qsvgplace $b] }
      lappend seen($nm) $b
    }
  }
  set o {} ; foreach nm {qa qb qc} { lappend o [llength [lsort -unique $seen($nm)]] }
  return $o
}
xschem load [file join $S q.sch] ; settle
set qs {} ; set qs2 {} ; set qu {}
foreach nm {qa qb qc} {
  lappend qs [qsvgbar [qpic ${nm}_t svg ${nm}_t.svg]] ; lappend qu [qsvgbar [qpic ${nm}_u svg ${nm}_u.svg]]
  lappend qs2 [qsvgbar [qpic ${nm}_t svg ${nm}_t_sized.svg 300 400]]
}
ccheck "Q1 the SVG of a selected ticked name whose bar is the picture's edge (a label and an output pin turned by a quarter, a level label upside down): the bar's line is whole inside the frame, its outer edge a pixel or more inside; the same with a size given; CONTROL the twin's file holds no bar" \
  [list $qs $qs2 $qu] {{{1 1} {1 1} {1 1}} {{1 1} {1 1} {1 1}} {{bars 0} {bars 0} {bars 0}}}
set qt0 {} ; foreach nm {qa qb qc} { lappend qt0 [qtwin $nm] }
set qhas [expr {[lindex [zbox qa_t] 0] < [lindex [zwire qa_t] 0]}]
zsteps zoom_in 4 ; xschem redraw ; settle
set qt1 {} ; foreach nm {qa qb qc} { lappend qt1 [qtwin $nm] }
check "Q2 the extent of a selected ticked name (`xschem get bbox_selected`) is its twin's, moved by the placing, at two zooms: the strip is no part of it (CONTROL where the font is measured: the kept box does hold a strip)" \
  [list $qt0 $qt1 [expr {$CAIRO ? $qhas : 1}]] {{1 1 1} {1 1 1} 1}
## right after a picture, with no draw in between: the kept boxes are of the session's zoom
qpic qa_t svg qa_after.svg ; qpic qc_t svg qc_after.svg 300 400
if {$GUI} { qpic qb_t png qb_after.png ; qpic qa_t png qa_after.png 300 400 }
set qk [qstrip]
xschem update_all_sym_bboxes ; set qfr [qstrip]
check "Q3 after the pictures of a selection the strip side of the kept boxes is where a measure at the session's zoom has it: the picture's zoom is not left in them" [expr {$qk eq $qfr}] 1
## with no display the lines of a picture are as wide as the session's zoom makes them (older
## than the bar), so the file's bytes are compared with a display only (Q5b)
ccheck "Q4 the frame of a selection's SVG and the place of the bar in it are the same whatever zooms went before: as loaded, after twenty steps out, after ten steps in, for each of the three names" [qhistory svg 1] {1 1 1}
xschem set_modify 0

## ---------------------------------------------------------------------------------------------
## what needs a display
if {!$GUI} {
  puts "skip: Q5-2389 the PNG of a selection, read as pixels, and the bytes of a selection's pictures after a zoom history (no display)"
  puts "skip: D-2389 the bar as pixels of the window (no display)"
  puts "skip: F-2389 the forms with real keys and a real pointer (no display)"
  finish
}

## ---------------------------------------------------------------------------------------------
## Q5 -- the PNG of a selection, read as pixels. The ink of each line of the picture from the
## side of the letters' tops (the columns from the left for a turned name, the rows from the
## top for a level one); the background is the picture's commonest colour.
proc qink {f side} {
  if {![file exists $f] || [catch {image create photo -file $f} img]} { return {} }
  set W [image width $img] ; set H [image height $img] ; set px {}
  for {set y 0} {$y < $H} {incr y} { set row {} ; for {set x 0} {$x < $W} {incr x} { lappend row [$img get $x $y] } ; lappend px $row }
  image delete $img
  set n {} ; foreach row $px { foreach p $row { dict incr n $p } }
  set bg {} ; set best 0 ; dict for {k v} $n { if {$v > $best} { set best $v ; set bg $k } }
  set o {}
  if {$side eq {x}} {
    for {set x 0} {$x < $W && $x < 12} {incr x} { set c 0 ; foreach row $px { if {[lindex $row $x] ne $bg} { incr c } } ; lappend o $c }
  } else {
    for {set y 0} {$y < $H && $y < 12} {incr y} { set c 0 ; foreach p [lindex $px $y] { if {$p ne $bg} { incr c } } ; lappend o $c }
  }
  return $o
}
## where the bar is: the first line from the edge that holds ink, where it is a line by itself
## (ten pixels of ink or more, the next line clear); -1 where the first ink is the letters'
proc qbar {lines} {
  set i 0
  foreach c $lines { if {$c > 0} break ; incr i }
  if {$i >= [llength $lines] - 1} { return -1 }
  return [expr {[lindex $lines $i] >= 10 && [lindex $lines [expr {$i + 1}]] == 0 ? $i : -1}]
}
if {!$CAIRO} {
  puts "skip: Q5-2389 the PNG of a selection, read as pixels (this build has no cairo: its texts are strokes of the vector font)"
} else {
  xschem load [file join $S q.sch] ; settle
  set qd {} ; set qb {} ; set qbu {} ; set qd2 {}
  foreach {nm side} {qa x qb x qc y} {
    set ft [qpic ${nm}_t png ${nm}_t.png] ; set fu [qpic ${nm}_u png ${nm}_u.png]
    lappend qd [expr {[file exists $ft] && [file exists $fu] && [rfile $ft] ne [rfile $fu]}]
    lappend qb [expr {[qbar [qink $ft $side]] >= 1}] ; lappend qbu [qbar [qink $fu $side]]
    set ft [qpic ${nm}_t png ${nm}_t_sized.png 300 400] ; set fu [qpic ${nm}_u png ${nm}_u_sized.png 300 400]
    lappend qd2 [expr {[file exists $ft] && [file exists $fu] && [rfile $ft] ne [rfile $fu]}]
  }
  check "Q5 the PNG of a selected ticked name whose bar is the picture's edge is not its twin's picture, and the bar is in it: from the edge clear lines, then one line of ink by itself, then a clear line before the letters; with a size given it is not the twin's either; CONTROL the twin's picture has no such line" \
    [list $qd $qb $qd2 $qbu] {{1 1 1} {1 1 1} {1 1 1} {-1 -1 -1}}
  ## a selected text of the sheet that carries the tick: its bar is above its own box
  proc qpict {n name} {
    set f [file join $::S $name] ; file delete $f
    xschem unselect_all ; xschem select text $n
    if {[xschem get lastsel] != 1} { return [file join $::S not_selected] }
    catch {xschem print png $f}
    return $f
  }
  set ft [qpict 0 qt_t.png] ; set fu [qpict 1 qt_u.png]
  check "Q6 the PNG of a selected ticked TEXT of the sheet holds its bar too: clear lines, the bar by itself, a clear line, the letters; CONTROL the twin's picture has no such line" \
    [list [expr {[qbar [qink $ft y]] >= 1}] [qbar [qink $fu y]]] {1 -1}
  check "Q5b the PNG and the SVG of a selection are the same file whatever zooms went before, for each of the three names" [list [qhistory png] [qhistory svg]] {{1 1 1} {1 1 1}}
  xschem set_modify 0
}

## ---------------------------------------------------------------------------------------------
## D -- the bar as pixels. The window takes a size of its own first (the place and size of the
## last window of a whole run are handed on), and every case is measured inside the box the
## product gives for its instance.
set geom0 [wm geometry .]
wm geometry . 1100x800
set dl [clock milliseconds]
while {[winfo width .] < 1000 && [clock milliseconds] - $dl < 5000} { update ; after 30 }
proc colours {} { return [string tolower [expr {$::dark_colorscheme ? $::dark_colors : $::light_colors}]] }
## the grid's points would be marks of their own inside a text's box
set grid0 $::draw_grid ; set ::draw_grid 0
proc w2s {x y} {
  list [expr {int(floor(($x + [xschem get xorigin]) / [xschem get zoom]))}] \
       [expr {int(floor(($y + [xschem get yorigin]) / [xschem get zoom]))}]
}
## the window's pixels over a box of the sheet, as rows; with `turned` the rows are the
## window's columns, so that a text turned by a quarter reads along the rows too
proc shot {x1 y1 x2 y2 turned} {
  settle ; xschem window_snapshot take 1
  lassign [w2s $x1 $y1] a b ; lassign [w2s $x2 $y2] c d
  if {$a < 0} { set a 0 } ; if {$b < 0} { set b 0 }
  set ::SHOT_AT [list $a $b]
  set w [expr {$c - $a + 1}] ; set h [expr {$d - $b + 1}]
  if {$w < 1 || $h < 1} { return {} }
  set px [xschem window_snapshot pixels 1 $a $b $w $h]
  set w [expr {[llength $px] / $h}]
  set rows {}
  for {set y 0} {$y < $h} {incr y} { lappend rows [lrange $px [expr {$y * $w}] [expr {($y + 1) * $w - 1}]] }
  if {!$turned} { return $rows }
  set cols {}
  for {set x 0} {$x < $w} {incr x} { set c {} ; foreach r $rows { lappend c [lindex $r $x] } ; lappend cols $c }
  return $cols
}
## what a shot holds. The INK is the commonest colour that is neither the background nor the
## pins' own; a MARK is any pixel that is neither of those two (the letters' edges are shades
## between the ink and the background, and small letters are shades only). Out: the marks'
## first and last row and column, and the BAR: the longest run of pure ink in the first rows
## of the marks (a fifth of the font's height), with its row, its first column, its thickness
## in rows, and the rows with no mark between it and the next mark under it. {} with no mark.
proc measure {rows fontpx} {
  set bg [lindex [colours] 0] ; set pin [lindex [colours] 5]
  set hist {} ; set marks {}
  set y0 -1 ; set y1 -1 ; set x0 -1 ; set x1 -1 ; set y 0
  foreach r $rows {
    set xs {} ; set x 0
    foreach p $r { if {$p ne $bg && $p ne $pin} { dict incr hist $p ; lappend xs $x } ; incr x }
    lappend marks $xs
    if {[llength $xs]} {
      if {$y0 < 0} { set y0 $y } ; set y1 $y
      if {$x0 < 0 || [lindex $xs 0] < $x0} { set x0 [lindex $xs 0] }
      if {[lindex $xs end] > $x1} { set x1 [lindex $xs end] }
    }
    incr y
  }
  if {![dict size $hist]} { return {} }
  set ink {} ; set best 0
  dict for {c k} $hist { if {$k > $best} { set best $k ; set ink $c } }
  set band [expr {max(2, int(round(0.2 * $fontpx)))}]
  set run 0 ; set rrow -1 ; set rcol -1
  for {set y $y0} {$y < $y0 + $band && $y <= $y1} {incr y} {
    set r [lindex $rows $y] ; set n 0 ; set x 0
    foreach p $r {
      if {$p eq $ink} { incr n ; if {$n > $run} { set run $n ; set rrow $y ; set rcol [expr {$x - $n + 1}] } } else { set n 0 }
      incr x
    }
  }
  ## the bar's thickness: the rows from its first one that are ink over its whole length;
  ## the clear rows: those after it with no mark under the bar
  set th 0 ; set gap 0
  if {$run > 0} {
    for {set y $rrow} {$y <= $y1} {incr y} {
      set seg [lrange [lindex $rows $y] $rcol [expr {$rcol + $run - 1}]]
      if {[llength [lsearch -all -exact $seg $ink]] == $run} { incr th } else break
    }
    for {set y [expr {$rrow + $th}]} {$y <= $y1} {incr y} {
      set hit 0
      foreach x [lindex $marks $y] { if {$x >= $rcol && $x < $rcol + $run} { set hit 1 ; break } }
      if {$hit} break
      incr gap
    }
    if {$y > $y1} { set gap 0 }   ;# nothing under the bar at all: no letters, no clear rows to speak of
  }
  return [dict create ink $ink y0 $y0 y1 $y1 x0 $x0 x1 $x1 run $run row $rrow col $rcol th $th gap $gap]
}
## one instance measured: its box (as the product gives it) with a small margin
proc inst_measure {i size turned} {
  lassign [box $i] x1 y1 x2 y2
  set fontpx [expr {$size * 52.0 / [xschem get zoom]}]
  set m [measure [shot [expr {$x1 - 3}] [expr {$y1 - 3}] [expr {$x2 + 3}] [expr {$y2 + 3}] $turned] $fontpx]
  if {$m eq {}} { return {} }
  dict set m fontpx $fontpx
  return $m
}
## the verdicts of a measure, as words: `bar` a run of at least 1.2 times the font's height
## at the top of the ink; `clear` one clear row at least between the bar and the letters and
## no more than a third of the font's height; `none` no run of 0.9 times the font's height
proc verdict {m} {
  if {$m eq {}} { return noink }
  set f [dict get $m fontpx] ; set o {}
  if {[dict get $m run] >= 1.2 * $f} {
    lappend o bar
    if {[dict get $m gap] >= 1 && [dict get $m gap] <= 0.34 * $f + 1} { lappend o clear } else { lappend o gap=[dict get $m gap] }
    if {[dict get $m row] - [dict get $m y0] <= 1} { lappend o top } else { lappend o row=[expr {[dict get $m row] - [dict get $m y0]}] }
  } elseif {[dict get $m run] < 0.9 * $f} { lappend o none } else { lappend o run=[dict get $m run] }
  return $o
}
## The bar of the screen and the bar of the SVG file of the same view, side by side. The
## file's coordinates are the window's pixels. Each bar as {begin end across}: begin and end
## along the text, across the place of its middle the other way.
proc screen_bar {m turned} {
  lassign $::SHOT_AT a b
  set lo [expr {($turned ? $b : $a) + [dict get $m col]}]
  return [list $lo [expr {$lo + [dict get $m run]}] [expr {($turned ? $a : $b) + [dict get $m row] + [dict get $m th] / 2.0}]]
}
proc svg_bars {txt} {
  set o {}
  foreach e [svg_texts [svg_of view.svg]] {
    if {[lindex $e 0] ne $txt} continue
    if {![regexp {translate\(([-0-9.e+]+), ([-0-9.e+]+)\)( rotate\(270\))?} [lindex $e 1] -> tx ty turned]} continue
    foreach bar [lindex $e 3] {
      lassign $bar x1 y x2 lw
      if {$turned eq {}} { lappend o [list [expr {$tx + $x1}] [expr {$tx + $x2}] [expr {$ty + $y}]] } \
      else { lappend o [list [expr {$ty - $x2}] [expr {$ty - $x1}] [expr {$tx + $y}]] }
    }
  }
  return $o
}
## how far the file's nearest bar of that text lies from the screen's: the largest of the
## three differences, in pixels, rounded up; `nobar` if either has none
proc bar_apart {m turned txt} {
  if {$m eq {} || [dict get $m run] < 1} { return nobar }
  lassign [screen_bar $m $turned] lo hi mid
  set best nobar
  foreach sb [svg_bars $txt] {
    lassign $sb slo shi smid
    set d [expr {max(abs($slo - $lo), abs($shi - $hi), abs($smid - $mid))}]
    if {$best eq {nobar} || $d < $best} { set best $d }
  }
  return [expr {$best eq {nobar} ? $best : int(ceil($best))}]
}
xschem load [file join $S a.sch]
proc view {k} {
  ## k 1: one unit of the sheet is one pixel, the zoom of a sheet at work (a label's letters
  ## are 17 pixels high); k 3: three times that; a k under 1 is a sheet seen from far away.
  ## The cases are brought into the window by turn (bring).
  xschem origin - - [expr {1.0 / double($k)}] ; settle
}
proc bring {i} {
  lassign [box $i] x1 y1 x2 y2
  set z [xschem get zoom]
  xschem origin [expr {-($x1 + $x2) / 2.0 + [winfo width .drw] * $z / 2.0}] [expr {-($y1 + $y2) / 2.0 + [winfo height .drw] * $z / 2.0}]
  settle
}
proc bring_at {cx cy} {
  set z [xschem get zoom]
  xschem origin [expr {-$cx + [winfo width .drw] * $z / 2.0}] [expr {-$cy + [winfo height .drw] * $z / 2.0}]
  settle
}
if {!$CAIRO} {
  puts "skip: D-2389 the bar as pixels of the window, and E8 and E9 with it (this build has no cairo: its texts are strokes of the vector font, and these rows' measures are those of a font of the screen)"
} else {
foreach k {1 3} {
  view $k
  set got {} ; set exp {}
  foreach {tag size} {t_one 0.33 t_ipin 0.33 t_opin 0.33 t_iopin 0.33 t_wire 0.27 t_1 0.33 t_yes 0.33} {
    bring $IDX($tag) ; lappend got $tag [verdict [inst_measure $IDX($tag) $size 0]] ; lappend exp $tag {bar clear top}
  }
  check "D1 (zoom x$k) the bar is drawn: a straight run of the text's own colour over the name, above the letters with a clear row between, as the ink's topmost row -- a label, a pin of each direction, a wire label, the attribute spelled 1 and yes" $got $exp
  set got {} ; set exp {}
  foreach {tag size} {u_one 0.33 u_ipin 0.33 u_opin 0.33 u_iopin 0.33 u_wire 0.27 u_false 0.33 u_0 0.33 t_plain 0.33} {
    bring $IDX($tag) ; lappend got $tag [verdict [inst_measure $IDX($tag) $size 0]] ; lappend exp $tag none
  }
  check "D2 (zoom x$k) no bar where no tick is, where the attribute says false or 0, and over a ticked name that has no underscore" $got $exp
  ## the bus: the bar is as long as the bar of the bare name, and the ink goes on to its right
  bring $IDX(t_one) ; set m1 [inst_measure $IDX(t_one) 0.33 0]
  bring $IDX(t_bus) ; set mb [inst_measure $IDX(t_bus) 0.33 0]
  bring $IDX(t_user) ; set mu [inst_measure $IDX(t_user) 0.33 0]
  set f [dict get $mb fontpx]
  check "D3 (zoom x$k) `_data\[3:0\]`: the bar is the bar of `_data` (the same length), it begins where the ink begins, and the range goes on to its right with nothing above it" \
    [list [expr {abs([dict get $mb run] - [dict get $m1 run]) <= 1}] \
          [expr {[dict get $mb col] - [dict get $mb x0] <= 0.2 * $f}] \
          [expr {[dict get $mb x1] - ([dict get $mb col] + [dict get $mb run]) >= 1.5 * $f}]] {1 1 1}
  set f [dict get $mu fontpx]
  check "D4 (zoom x$k) `name1,_name2,name3`: the bar lies over the second member alone: ink of two fonts' heights at least on its left and on its right, and it is no longer than a third of the whole" \
    [list [verdict $mu] [expr {[dict get $mu col] - [dict get $mu x0] >= 2 * $f}] \
          [expr {[dict get $mu x1] - ([dict get $mu col] + [dict get $mu run]) >= 2 * $f}] \
          [expr {[dict get $mu run] < 0.4 * ([dict get $mu x1] - [dict get $mu x0])}]] {{bar clear top} 1 1 1}
  ## the SVG file of the same view (mu is the measure of the view as it stands)
  set au [bar_apart $mu 0 {name1,name2,name3}]
  bring $IDX(t_bus) ; set ab [bar_apart [inst_measure $IDX(t_bus) 0.33 0] 0 {data[3:0]}]
  bring $IDX(t_ipin) ; set ai [bar_apart [inst_measure $IDX(t_ipin) 0.33 0] 0 RESET]
  check "E8 (zoom x$k) the SVG file of the view carries each bar where the screen shows it: its two ends and its height agree with the screen's bar to three pixels (the screen's letters are fitted to its pixels, the file's are not) -- the user's example, the bus, a pin" \
    [list [expr {$au ne {nobar} && $au <= 3}] [expr {$ab ne {nobar} && $ab <= 3}] [expr {$ai ne {nobar} && $ai <= 3}]] {1 1 1}
}
## from far away (the letters about 8 pixels high): the bar is there and is the ink's top
## row; the letters' own pixels are too few there for the other measures
view 0.45
set got {} ; set exp {}
foreach {tag size} {t_one 0.33 t_ipin 0.33 t_opin 0.33 t_bus 0.33} {
  bring $IDX($tag) ; set m [inst_measure $IDX($tag) $size 0]
  lappend got $tag [list [expr {$m ne {} && [dict get $m run] >= 1.2 * [dict get $m fontpx]}] [expr {$m ne {} && [dict get $m row] == [dict get $m y0]}] [expr {$m ne {} && [dict get $m gap] >= 1}]]
  lappend exp $tag {1 1 1}
}
check "D9 (a sheet seen from far away, letters about 8 pixels high) the bar is still a straight run at the top of the ink with a clear row under it" $got $exp
set got {} ; set exp {}
foreach {tag size} {u_one 0.33 u_ipin 0.33} {
  bring $IDX($tag) ; set m [inst_measure $IDX($tag) $size 0]
  lappend got $tag [expr {$m eq {} || [dict get $m run] < 0.9 * [dict get $m fontpx]}] ; lappend exp $tag 1
}
check "D10 (the same zoom) no bar on the twins" $got $exp
## the four rotations and both flips, each beside its twin with no tick
set body $head ; set n 0
foreach rot {0 1 2 3} { foreach flip {0 1} {
  append body "\nC {lab_pin.sym} [expr {$rot * 300}] [expr {$flip * 300}] $rot $flip {name=l$n lab=_gate overbar=true}" ; set RT($rot,$flip) $n ; incr n
  append body "\nC {lab_pin.sym} [expr {$rot * 300 + 120}] [expr {$flip * 300 + 120}] $rot $flip {name=l$n lab=_gate}" ; set RU($rot,$flip) $n ; incr n
} }
wfile [file join $S r.sch] $body
xschem load [file join $S r.sch]
foreach k {1 3} {
  view $k
  set got {} ; set exp {} ; set gotu {} ; set expu {} ; set inbox {}
  foreach rot {0 1 2 3} { foreach flip {0 1} {
    set turned [expr {$rot & 1}]
    bring $RT($rot,$flip) ; set m [inst_measure $RT($rot,$flip) 0.33 $turned]
    lappend got "$rot,$flip" [verdict $m] ; lappend exp "$rot,$flip" {bar clear top}
    bring $RU($rot,$flip) ; lappend gotu "$rot,$flip" [verdict [inst_measure $RU($rot,$flip) 0.33 $turned]] ; lappend expu "$rot,$flip" none
  } }
  bring $RT(1,0) ; set a1 [bar_apart [inst_measure $RT(1,0) 0.33 1] 1 gate]
  bring $RT(2,0) ; set a2 [bar_apart [inst_measure $RT(2,0) 0.33 0] 0 gate]
  bring $RT(0,1) ; set a3 [bar_apart [inst_measure $RT(0,1) 0.33 0] 0 gate]
  check "E9 (zoom x$k) the SVG file's bar turns with the text as the screen's does: a label turned by a quarter, one turned by a half, one flipped -- each to three pixels of the screen's" \
    [list [expr {$a1 ne {nobar} && $a1 <= 3}] [expr {$a2 ne {nobar} && $a2 <= 3}] [expr {$a3 ne {nobar} && $a3 <= 3}]] {1 1 1}
  check "D5 (zoom x$k) the bar turns and flips with the text: at each of the four rotations and both flips it is a straight run above the letters (for a text turned by a quarter: beside them, on the side of their tops)" $got $exp
  check "D6 (zoom x$k) the twins with no tick, turned and flipped the same: no bar" $gotu $expu
}
## the box takes the bar in: the instance's box, in the window, holds the bar's row (D1 to D5
## measure INSIDE the box plus 3 units; here with no margin at all)
view 3 ; bring $RT(0,0)
lassign [box $RT(0,0)] x1 y1 x2 y2
check "D7 the instance's own box, with no margin, holds the bar" [verdict [dict merge [measure [shot $x1 $y1 $x2 $y2 0] [expr {0.33 * 52 / [xschem get zoom]}]] [dict create fontpx [expr {0.33 * 52 / [xschem get zoom]}]]]] {bar clear top}
## The box of a barred text. Selected in the look that draws a box, under the pointer and in
## hand, the box's edge lies above the bar with a row of the background between the two. A
## shot is read downward over the middle of the bar's columns (which the shot of the same
## place with nothing selected gives): the first row that carries a mark there is the box's
## edge, then come the rows with none, then the bar. Out: the edge (`whole` where every
## column of it is marked, else how many are: an outline of dashes), the clear rows, and 1
## where the row after them is marked over all those columns.
proc box_over_bar {rows col run} {
  set bg [lindex [colours] 0]
  set c1 [expr {$col + $run / 5}] ; set c2 [expr {$col + $run - 1 - $run / 5}] ; set w [expr {$c2 - $c1 + 1}]
  set state 0 ; set edge 0 ; set clear 0 ; set bar 0
  foreach r $rows {
    set n 0 ; foreach p [lrange $r $c1 $c2] { if {$p ne $bg} { incr n } }
    if {$state == 0} { if {$n} { set edge $n ; set state 1 } ; continue }
    if {!$n} { incr clear ; continue }
    set bar [expr {$n == $w}] ; break
  }
  return [list [expr {$edge == $w ? {whole} : $edge}] $clear $bar]
}
## the same as three words: `edge` (`dashes` for an outline of dashes), `clear`, `bar`
proc box_words {rows col run} {
  lassign [box_over_bar $rows $col $run] edge clear bar
  return [list [expr {$edge eq {whole} ? {edge} : $edge > 0 ? {dashes} : {noedge}}] [expr {$clear >= 1 ? {clear} : {fused}}] [expr {$bar ? {bar} : {nobar}}]]
}
proc wide {x1 y1 x2 y2} { return [shot [expr {$x1 - 8}] [expr {$y1 - 8}] [expr {$x2 + 8}] [expr {$y2 + 8}] 0] }
proc pointer {px py} { event generate .drw <Motion> -x $px -y $py -when now ; update }
proc pointer_away {} { pointer 3 3 ; settle }
## One barred thing at the zoom that is set: its place as a box of the sheet, its letters'
## height in units, the command that selects it, and how far it is carried in hand (units, a
## whole number of pixels at the zooms used). Out, by name: `sel` `hov` `hand` as the three
## words above, and `selgo` `hovgo` `handgo`: 1 where the window is afterwards, to the pixel,
## what it was before.
proc box_rows {x1 y1 x2 y2 units selcmd dx dy} {
  set f [expr {$units / [xschem get zoom]}]
  pointer_away
  set U [wide $x1 $y1 $x2 $y2] ; lassign $::SHOT_AT ax ay
  set m [measure $U $f]
  set o [dict create sel nobar hov nobar hand nobar selgo - hovgo - handgo -]
  if {$m eq {} || [dict get $m run] < 1.2 * $f} { return $o }
  set col [dict get $m col] ; set run [dict get $m run] ; set brow [dict get $m row]
  uplevel #0 $selcmd ; settle
  dict set o sel [box_words [wide $x1 $y1 $x2 $y2] $col $run]
  xschem unselect_all ; settle
  dict set o selgo [expr {[wide $x1 $y1 $x2 $y2] eq $U}]
  pointer [expr {$ax + $col + $run / 2}] [expr {$ay + $brow + int(0.6 * $f)}] ; settle
  dict set o hov [box_words [wide $x1 $y1 $x2 $y2] $col $run]
  pointer_away
  dict set o hovgo [expr {[wide $x1 $y1 $x2 $y2] eq $U}]
  ## in hand: taken up at a point of the sheet and carried by dx, dy
  uplevel #0 $selcmd ; settle
  xschem move_objects start 0 0
  xschem move_objects step $dx $dy ; settle
  dict set o hand [box_words [wide [expr {$x1 + $dx}] [expr {$y1 + $dy}] [expr {$x2 + $dx}] [expr {$y2 + $dy}]] $col $run]
  catch {xschem abort_operation} ; xschem unselect_all ; pointer_away
  dict set o handgo [expr {[wide $x1 $y1 $x2 $y2] eq $U}]
  return $o
}
set style0 $::selection_style ; set hov0 $::hover_highlight
set ::selection_style brightbox ; set ::hover_highlight 1 ; xschem build_colors
xschem load [file join $S a.sch]
foreach key {sel hov hand go} { set G($key) {} ; set X($key) {} }
foreach k {0.45 1 3.4} {
  view $k ; bring $IDX(t_one)
  set o [box_rows {*}[box $IDX(t_one)] [expr {0.33 * 52}] [list xschem select instance $IDX(t_one)] 60 -60]
  lappend G(sel) $k [dict get $o sel] ; lappend X(sel) $k {edge clear bar}
  lappend G(hov) $k [dict get $o hov] ; lappend X(hov) $k {dashes clear bar}
  lappend G(hand) $k [lrange [dict get $o hand] 1 2] ; lappend X(hand) $k {clear bar}
  lappend G(go) $k [list [dict get $o selgo] [dict get $o hovgo] [dict get $o handgo]] ; lappend X(go) $k {1 1 1}
}
check "D11 a ticked label selected in the look that draws a box, its letters about 8, 17 and 58 pixels high: the bar is whole, the box's edge runs above it over its whole length, and a row of the background at least lies between the two" $G(sel) $X(sel)
check "D12 the same label under the pointer: the outline that follows the pointer lies above the bar with a clear row between" $G(hov) $X(hov)
check "D13 the same label in hand: it is carried with its bar, and the box of the thing in hand lies above the bar with a clear row between" $G(hand) $X(hand)
check "D13b let go, the pointer gone, put back: each time the window is, to the pixel, what it was before" $G(go) $X(go)
## a text of the sheet: on the screen, selected, under the pointer, in hand
foreach key {scr sel hov hand go cls} { set G($key) {} ; set X($key) {} }
foreach k {1 3} {
  view $k
  set f [expr {0.4 * 52.0 / [xschem get zoom]}]
  bring_at 461 409 ; set mu [measure [shot 392 386 530 432 0] $f] ; if {$mu ne {}} { dict set mu fontpx $f }
  bring_at 461 309 ; set mt [measure [shot 392 286 530 332 0] $f] ; if {$mt ne {}} { dict set mt fontpx $f }
  lappend G(scr) $k [list [verdict $mt] [verdict $mu]] ; lappend X(scr) $k {{bar clear top} none}
  set o [box_rows 392 286 530 332 [expr {0.4 * 52}] {xschem select text 0} 0 -70]
  lappend G(sel) $k [dict get $o sel] ; lappend X(sel) $k {edge clear bar}
  lappend G(hov) $k [dict get $o hov] ; lappend X(hov) $k {dashes clear bar}
  lappend G(hand) $k [lrange [dict get $o hand] 1 2] ; lappend X(hand) $k {clear bar}
  lappend G(go) $k [list [dict get $o selgo] [dict get $o hovgo] [dict get $o handgo]] ; lappend X(go) $k {1 1 1}
  ## the look `Classic` marks a selected text with a box of its own drawing, measured by the
  ## selection's own hand: the box of the text AS DRAWN ends where the letters end, not the
  ## width of an underscore further
  set ::selection_style classic ; xschem build_colors ; xschem redraw ; settle
  pointer_away
  set U2 [wide 392 286 530 332] ; set m2 [measure $U2 $f]
  xschem select text 0 ; settle
  set m3 [measure [wide 392 286 530 332] $f]
  xschem unselect_all ; settle
  if {$m2 eq {} || $m3 eq {}} { lappend G(cls) $k noink } else {
    set over [expr {[dict get $m3 x1] - [dict get $m2 x1]}]
    lappend G(cls) $k [list [expr {$over >= 0 && $over <= 0.25 * $f ? 1 : "the box ends $over pixels after the letters"}] [expr {[dict get $m3 y0] < [dict get $m2 y0]}] [expr {[wide 392 286 530 332] eq $U2}]]
  }
  lappend X(cls) $k {1 1 1}
  set ::selection_style brightbox ; xschem build_colors ; xschem redraw ; settle
}
check "D14 a ticked text of the sheet on the screen: its first member under a bar, a clear row between, the ink's topmost row; the same text with no tick shows none" $G(scr) $X(scr)
check "D15 that text selected: drawn with its bar, the box's edge above it with a clear row between" $G(sel) $X(sel)
check "D15b that text under the pointer: the same" $G(hov) $X(hov)
check "D16 that text in hand: carried with its bar, the box above it with a clear row between" $G(hand) $X(hand)
check "D16b let go, the pointer gone, put back: the window is what it was" $G(go) $X(go)
check "D15c that text selected in the look `Classic`: the selection's own box ends with the letters as drawn (within a quarter of their height: no underscore's width further) and begins above the bar; let go, the window is what it was" $G(cls) $X(cls)
set ::selection_style $style0 ; set ::hover_highlight $hov0 ; xschem build_colors ; xschem redraw ; settle
## the name a symbol pin owns, on the screen (the symbols of Y7b)
xschem load [file join $S top3.sch]
set got {} ; set exp {}
foreach k {3 6} {
  view $k
  set f [expr {0.2 * 52.0 / [xschem get zoom]}]
  bring_at 0 0 ; set mt [measure [shot -17 -9 19 8 0] $f] ; if {$mt ne {}} { dict set mt fontpx $f }
  bring_at 300 0 ; set mu [measure [shot 283 -9 319 8 0] $f] ; if {$mu ne {}} { dict set mu fontpx $f }
  lappend got $k [list [verdict $mt] [verdict $mu]] ; lappend exp $k {{bar clear top} none}
}
check "D17 the name a symbol pin owns, on an instance: under a bar where the pin carries the attribute, with its underscore and no bar on the twin" $got $exp
## the tick is armed for one text and no longer: a sheet whose last text drawn is a ticked
## label leaves nothing armed for whatever is drawn next by a place that does not ask
wfile [file join $S lk.sch] "$head\nC {lab_pin.sym} 0 0 0 0 {name=l1 lab=_x overbar=true}"
xschem load [file join $S lk.sch] ; settle
xschem redraw ; set armed [xschem get overbar_armed]
check "D18 after a redraw of a sheet whose only text is a ticked label nothing stays armed: a text drawn next with no tick of its own gets no bar" $armed 0
## a block's pin: the text of the symbol made in Y, measured over the text's own place
xschem load [file join $S top.sch]
proc pin_text_measure {ix iy symfile name turned} {
  set l {} ; foreach ln [split [rfile $symfile] \n] { if {[string match "T \{$name\} *" $ln]} { set l $ln } }
  lassign [lrange $l 2 3] tx ty ; set flip [lindex $l 5]
  set fontpx [expr {0.2 * 52.0 / [xschem get zoom]}]
  if {$flip} { set xa [expr {$ix + $tx - 60}] ; set xb [expr {$ix + $tx + 2}] } else { set xa [expr {$ix + $tx - 2}] ; set xb [expr {$ix + $tx + 60}] }
  xschem origin [expr {-$xa + 200 * [xschem get zoom]}] [expr {-($iy + $ty) + 200 * [xschem get zoom]}] ; settle
  set m [measure [shot $xa [expr {$iy + $ty - 2}] $xb [expr {$iy + $ty + 11}] $turned] $fontpx]
  if {$m ne {}} { dict set m fontpx $fontpx }
  return $m
}
foreach k {2 5} {
  view $k
  check "D8 (zoom x$k) an instance of the block made from a sheet with ticked pins: the bar over an input's name (text on the left side) and over an output's (on the right); the twin block shows none" \
    [list [verdict [pin_text_measure 0 0 [file join $S yt blk.sym] _RSTN 0]] [verdict [pin_text_measure 0 0 [file join $S yt blk.sym] _BUSY 0]] \
          [verdict [pin_text_measure 600 0 [file join $S yu blk.sym] _RSTN 0]]] {{bar clear top} {bar clear top} none}
}
}

## ---------------------------------------------------------------------------------------------
## F -- the forms, with real keys and a real pointer
set RK [file join $here real_keys.py]
proc rk_ok {} { return [expr {![catch {exec python3 $::RK $::env(DISPLAY) probe}]}] }
proc rk {args} { catch {exec python3 $::RK $::env(DISPLAY) run {*}$args} r ; update ; return $r }
proc wait_for {script {ms 4000}} {
  set dl [expr {[clock milliseconds] + $ms}]
  while {[clock milliseconds] < $dl} { update ; if {[uplevel #0 $script]} { return 1 } ; after 25 }
  return 0
}
proc kids {w} { set o {} ; set q [list $w] ; while {[llength $q]} { set c [lindex $q 0] ; set q [lrange $q 1 end] ; foreach k [winfo children $c] { if {[winfo toplevel $k] eq $w} { lappend o $k ; lappend q $k } } } ; return $o }
proc widget_of {w classes text} { foreach k [kids $w] { if {[winfo class $k] in $classes} { set t {} ; catch {set t [string trim [$k cget -text]]} ; if {$t eq $text} { return $k } } } ; return {} }
## A real click on a widget, at dx,dy inside it. The widget's window is brought to the front
## first and the click waits until the place is the widget's own: another window of this
## xschem (the main one after a click on the sheet, the log's window) may lie over it.
proc click_at {w dx dy} {
  if {![winfo exists $w]} { return 0 }
  set top [winfo toplevel $w]
  raise $top ; update
  set x [expr {[winfo rootx $w] + $dx}] ; set y [expr {[winfo rooty $w] + $dy}]
  set seen [wait_for [list apply {{x y top} { set u [winfo containing $x $y] ; expr {$u ne {} && [winfo toplevel $u] eq $top} }} $x $y $top] 3000]
  rk m:$x,$y w:120 b:1 w:150
  return $seen
}
## near its left edge, where a check box has its box
proc click_widget {w} { if {![winfo exists $w]} { return 0 } ; click_at $w 9 [expr {[winfo height $w] / 2}] }
proc sheet_xy {x y} { lassign [w2s $x $y] a b ; return [expr {[winfo rootx .drw] + $a}],[expr {[winfo rooty .drw] + $b}] }
proc keys_to_sheet {} { rk m:[sheet_xy 150 250] w:100 ; raise . ; focus -force .drw ; update ; return [test_keyboard_where .drw] }
proc ob {i} { if {$i < 0} { return {no such label} } ; return [xschem getprop instance $i overbar] }
proc click_mid {w} { if {![winfo exists $w]} { return 0 } ; click_at $w [expr {[winfo width $w] / 2}] [expr {[winfo height $w] / 2}] }
## the box `Overbar` of the Edit Properties form that is up: its widget, or {} if none
proc prop_box {} {
  if {![winfo exists .dialog] || ![info exists ::slickprop::cur(entry,overbar)]} { return {} }
  set w $::slickprop::cur(entry,overbar)
  return [expr {[winfo exists $w] && [winfo ismapped $w] ? $w : {}}]
}
## A form is moved beside the main window as soon as it is up, to the side that has the
## room: where the window manager puts it is its own business, and a form lying over the
## wire would take the click meant for the wire.
proc park {w} {
  if {![winfo exists $w]} { return 0 }
  update
  set fw [expr {max([winfo width $w], [winfo reqwidth $w])}]
  set x [expr {[winfo rootx .] + [winfo width .] + 30}]
  if {$x + $fw > [winfo screenwidth .]} { set x [expr {max(0, [winfo rootx .] - $fw - 40)}] }
  wm geometry $w +$x+[expr {[winfo rooty .] + 40}]
  raise $w
  return [wait_for [list apply {{w x} { expr {[winfo exists $w] && abs([winfo rootx $w] - $x) < 60} }} $w $x]]
}
## A real click on a place of the sheet. If another window lies over the place the main
## window is brought to the front first; a place that stays covered is noted in COVERED and
## the rows read that list: it must stay empty.
set COVERED {}
proc sheet_click {x y} {
  lassign [split [sheet_xy $x $y] ,] rx ry
  rk m:$rx,$ry w:200
  if {[winfo containing $rx $ry] ne {.drw}} { raise . ; update ; after 150 ; update }
  set under [winfo containing $rx $ry]
  if {$under ne {.drw}} { lappend ::COVERED [list $x $y $under] }
  rk b:1 w:200
}
## Letters typed into a field, only once the keyboard is in it: letters that went to the
## sheet would be commands there. A field the keyboard did not reach is noted in ASTRAY.
set ASTRAY {}
proc type_into {w text} {
  if {[test_keyboard_where $w] ne $w} { lappend ::ASTRAY $w ; return 0 }
  rk t:$text w:150
  return 1
}
## a label or a pin was put down: the sheet holds n instances and none hangs on the pointer
proc dropped {n} { return [wait_for [list apply {{n} { expr {[xschem get instances] == $n && !([xschem get ui_state] & 16384)} }} $n]] }
proc inst_of {lab} { for {set i 0} {$i < [xschem get instances]} {incr i} { if {[xschem getprop instance $i lab] eq $lab} { return $i } } ; return -1 }
## the instances of a saved sheet, each as the list of its record's fields (the attributes
## last); a record goes on over the lines its attributes take
proc clines {f} {
  set o {} ; set rec {}
  foreach l [split [rfile $f] \n] {
    if {$rec eq {} && ![string match {C *} $l]} continue
    set rec [expr {$rec eq {} ? $l : "$rec\n$l"}]
    if {[info complete $rec]} { lappend o [lrange $rec 1 end] ; set rec {} }
  }
  return [lsort $o]
}
if {![rk_ok]} {
  puts "skip: F-2389 the forms with real keys and a real pointer (no real keys on this display: [catch {exec python3 $::RK $::env(DISPLAY) probe} e] $e)"
} else {
  set ::overbar_default 0
  wfile [file join $S f.sch] "$head\nN 0 0 300 0 {lab=x}\nN 0 100 300 100 {lab=x}\nN 0 200 300 200 {lab=x}\nN 0 300 300 300 {lab=x}"
  xschem load [file join $S f.sch] ; view 1
  set LOG {} ; catch {set LOG [xschem get actionlog_filename]}
  set HASLOG [expr {$LOG ne {} && [file exists $LOG]}]
  set log0 [expr {$HASLOG ? [file size $LOG] : 0}]
  ## F1: the form by its key, the name typed, the box ticked by the pointer, the label put down
  set kb [keys_to_sheet]
  rk k:l
  set up [wait_for {winfo exists .addlabel.f.overbar}]
  park .addlabel
  set first [expr {$up ? [.addlabel.f.overbar instate selected] : {}}]
  type_into .addlabel.f.ename _en
  click_widget .addlabel.f.overbar
  set ticked [expr {$up ? [.addlabel.f.overbar instate selected] : {}}]
  sheet_click 100 0
  set d1 [dropped 1]
  check "F1 Add Wire Label by its key: the box `Overbar` is there, not ticked in a new session; ticked with the pointer; the label put down on the wire carries the attribute and its name as typed" \
    [list $kb $up $first $ticked $d1 [xschem getprop instance 0 lab] [ob 0]] {.drw 1 0 1 1 _en true}
  ## F2: the next label of the same form (a click into its field first: the keyboard is in the
  ## sheet after a label was put down), then the form closed and opened again
  click_at .addlabel.f.ename 20 8
  type_into .addlabel.f.ename _wr
  sheet_click 100 100
  set d2 [dropped 2]
  rk k:Escape w:150
  wait_for {expr {![winfo exists .addlabel]}}
  set closed [expr {![winfo exists .addlabel]}]
  keys_to_sheet
  rk k:l
  set up [wait_for {winfo exists .addlabel.f.overbar}]
  park .addlabel
  set kept [expr {$up ? [.addlabel.f.overbar instate selected] : {}}]
  type_into .addlabel.f.ename _rd
  sheet_click 100 200
  set d3 [dropped 3]
  check "F2 THE TICK IS REMEMBERED: the next label of the same form carries it, and after the form was closed and opened again its box comes up ticked and the label made then carries it too; every click fell on the sheet and every letter into the form's field" \
    [list $d2 [ob [inst_of _wr]] $closed $kept $d3 [ob [inst_of _rd]] $COVERED $ASTRAY] {1 true 1 1 1 true {} {}}
  ## F3: the box taken off, a label with no tick; the form closed
  click_widget .addlabel.f.overbar
  click_at .addlabel.f.ename 20 8
  type_into .addlabel.f.ename _cs
  sheet_click 100 300
  set d4 [dropped 4]
  rk k:Escape w:150 ; wait_for {expr {![winfo exists .addlabel]}}
  check "F3 the box taken off with the pointer: the next label carries no attribute, the ones before keep theirs" \
    [list $d4 [ob [inst_of _cs]] [ob [inst_of _en]] [ob [inst_of _wr]] [ob [inst_of _rd]] $COVERED $ASTRAY] {1 {} true true true {} {}}
  xschem saveas [file join $S f1.sch] schematic ; settle
  set C1 [clines [file join $S f1.sch]]
  check "F4 the sheet as saved: three labels hold ` overbar=true` after their name, the fourth does not" \
    [list [llength $C1] [llength [lsearch -all -regexp $C1 {lab=_(en|wr|rd) overbar=true\}$}]] [llength [lsearch -all -regexp $C1 {lab=_cs\}$}]]] {4 3 1}
  ## F5: Edit Properties of a label (the key q): the box shows the label's state; taken off, OK
  xschem unselect_all ; xschem select instance [inst_of _wr] ; settle
  keys_to_sheet
  rk k:q
  set up [wait_for {expr {[prop_box] ne {}}}]
  set cb [prop_box]
  set lbl {} ; catch {set lbl [[winfo parent $cb].l[string range [winfo name $cb] 1 end] cget -text]}   ;# the row's own label
  set shown {} ; catch {set shown $::slickprop::chk(overbar)}
  if {$cb ne {}} { click_mid $cb }
  set okb [widget_of .dialog {Button TButton} OK]
  if {$okb ne {}} { click_mid $okb }
  wait_for {expr {![winfo exists .dialog]}}
  check "F5 Edit Properties of a ticked label (the key q): the box `Overbar` comes up ticked; taken off with the pointer and OK pressed, the attribute is gone from that label alone" \
    [list $up $lbl $shown [ob [inst_of _wr]] [ob [inst_of _en]] [xschem getprop instance [inst_of _wr] lab]] {1 Overbar 1 {} true _wr}
  xschem saveas [file join $S f2.sch] schematic ; settle
  set C2 [clines [file join $S f2.sch]]
  set dif {} ; foreach a $C1 b $C2 { if {$a ne $b} { lappend dif [list [lindex $a end] [lindex $b end]] } }
  lassign [lindex $dif 0] was is
  check "F6 the sheet as saved after it: one record changed, the one of that label, and it is the record of before less its `overbar=true`" \
    [list [llength $dif] [regexp {lab=_wr overbar=true$} $was] [expr {[string trimright [string map {overbar=true {}} $was]] eq [string trimright $is]}]] {1 1 1}
  ## F7: one `u`
  keys_to_sheet
  rk k:u w:200
  wait_for {expr {[ob [inst_of _wr]] eq {true}}} 3000
  check "F7 ONE `u` gives the tick back, and nothing else moved" [list [ob [inst_of _wr]] [xschem get instances] [ob [inst_of _cs]]] {true 4 {}}
  ## F8: a tick put ON in Edit Properties
  xschem unselect_all ; xschem select instance [inst_of _cs] ; settle
  keys_to_sheet
  rk k:q
  set up [wait_for {expr {[prop_box] ne {}}}]
  set cb [prop_box]
  set lbl {} ; catch {set lbl [[winfo parent $cb].l[string range [winfo name $cb] 1 end] cget -text]}   ;# the row's own label
  set shown {} ; catch {set shown $::slickprop::chk(overbar)}
  if {$cb ne {}} { click_mid $cb }
  set okb [widget_of .dialog {Button TButton} OK]
  if {$okb ne {}} { click_mid $okb }
  wait_for {expr {![winfo exists .dialog]}}
  check "F8 Edit Properties of a label with no tick: the box comes up empty; ticked and OK pressed, the label carries overbar=true" [list $up $shown [ob [inst_of _cs]]] {1 0 true}
  ## F9: the Add Pin form: its own box, its own memory; the pin's form of the key q
  keys_to_sheet
  xschem unselect_all
  set addpin::name {} ; catch {xschem add_sch_pin} ; catch {addpin::open}
  set up [wait_for {winfo exists .addpin.f.overbar}]
  park .addpin
  set first [expr {$up ? [.addpin.f.overbar instate selected] : {}}]
  type_into .addpin.f.ename _irq
  click_widget .addpin.f.overbar
  sheet_click 200 250
  dropped 5
  rk k:Escape w:150 ; wait_for {expr {![winfo exists .addpin]}}
  set pi [inst_of _irq]
  check "F9 Add Pin: its box `Overbar` comes up empty though the label form's last tick was on (each form keeps its own); ticked, the pin put down carries the attribute" \
    [list $up $first [expr {$pi >= 0}] [expr {$pi >= 0 ? [ob $pi] : {}}] $COVERED $ASTRAY] {1 0 1 true {} {}}
  xschem unselect_all ; if {$pi >= 0} { xschem select instance $pi } ; settle
  keys_to_sheet
  rk k:q
  set up [wait_for {winfo exists .dialog.f.ob}]
  set shown {} ; catch {set shown $schpin::ob}
  if {$up} { click_widget .dialog.f.ob }
  set okb [expr {[winfo exists .dialog.b.ok] ? {.dialog.b.ok} : {}}]
  if {$okb ne {}} { click_mid $okb }
  wait_for {expr {![winfo exists .dialog]}}
  check "F10 Edit Pin (the key q on the pin): its box `Overbar` comes up ticked; taken off and OK pressed, the pin's attribute is gone and its name is as it was" \
    [list $up $shown [expr {$pi >= 0 ? [ob [inst_of _irq]] : {?}}] [expr {[inst_of _irq] >= 0}]] {1 1 {} 1}
  keys_to_sheet ; rk k:u w:200 ; wait_for {expr {[inst_of _irq] >= 0 && [ob [inst_of _irq]] eq {true}}} 3000
  check "F11 ONE `u` gives the pin its tick back" [list [expr {[inst_of _irq] >= 0 ? [ob [inst_of _irq]] : {gone}}]] {true}
  ## F12: the setting
  catch {destroy .addlabel}
  set addlabel::overbar_seen 0 ; set ::overbar_default 1
  keys_to_sheet ; rk k:l
  set up [wait_for {winfo exists .addlabel.f.overbar}]
  set first [expr {$up ? [.addlabel.f.overbar instate selected] : {}}]
  rk k:Escape w:150 ; wait_for {expr {![winfo exists .addlabel]}}
  set ::overbar_default 0
  check "F12 the setting `overbar_default` 1: the box of a session's first Add Wire Label form comes up ticked" [list $up $first] {1 1}
  xschem saveas [file join $S f3.sch] schematic ; settle
  set C3 [clines [file join $S f3.sch]]
  ## F13: the session log, given again in a second xschem
  if {!$HASLOG} {
    puts "skip: F13-2389 the session log's lines given again in a second xschem (this arm keeps no session log; run with --logdir)"
  } else {
    set f [open $LOG r] ; seek $f $log0 ; set new [read $f] ; close $f
    set lines {} ; foreach l [split $new \n] { if {[string trim $l] ne {} && [string index [string trim $l] 0] ne {#}} { lappend lines $l } }
    ## the lines of this session's saves are left out: the second xschem saves under its own name
    set keep {} ; foreach l $lines { if {![regexp {^xschem saveas } $l]} { lappend keep $l } }
    wfile [file join $S again.log] [join $keep \n]
    set dir [file join $S child] ; file mkdir [file join $dir home] ; file mkdir [file join $dir logdir]
    wfile [file join $dir f.sch] [rfile [file join $S f.sch]]
    wfile [file join $dir child.tcl] [string map [list @DIR@ $dir @LOG@ [file join $S again.log]] {
after 100000 {puts "CHILD DEADMAN" ; exit 9}
set no_recent_files 1 ; set ::autosave_backup 0
proc ::store_geom {args} {}
xschem load [file join {@DIR@} f.sch]
update
set rc [catch {replay_action_log_run {@LOG@}} r]
update
xschem saveas [file join {@DIR@} out.sch] schematic
set f [open [file join {@DIR@} report.txt] w] ; puts $f [list $rc $r [xschem get instances]] ; close $f
xschem set_modify 0
exit 0
}]
    set st 0
    if {[catch {exec env HOME=[file join $dir home] timeout 120 [info nameofexecutable] --pipe -q --norecent \
                  --logdir [file join $dir logdir] --script [file join $dir child.tcl] >& [file join $dir out.txt] < /dev/null}]} {
      set st [expr {[lindex $::errorCode 0] eq {CHILDSTATUS} ? [lindex $::errorCode 2] : -1}]
    }
    set rep {} ; catch {set rep [string trim [rfile [file join $dir report.txt]]]}
    set C4 {} ; catch {set C4 [clines [file join $dir out.sch]]}
    proc props_of {c} { set o {} ; foreach l $c { lappend o [lindex $l end] } ; return [lsort $o] }
    check "F13 the session log's lines of all of it (the labels and the pin put down, the boxes of the two property forms, the two `u`), given again in a second xschem on the same sheet: it ends with the same labels and pin, each with the same attributes" \
      [list $st [lindex $rep 0] [lindex $rep 2] [expr {[props_of $C4] eq [props_of $C3]}] [llength $C3]] [list 0 0 [llength $C3] 1 [llength $C3]]
    check "F14 the lines themselves: a label put down ticked is one line of the engine that carries the attribute; the property form's change is the form's own line" \
      [list [expr {[llength [lsearch -all -regexp $keep {^xschem instance .*lab=_en overbar=true}]] >= 1}] \
            [expr {[llength [lsearch -all -regexp $keep {overbar}]] >= 5}]] {1 1}
  }
  xschem set_modify 0
  ## F15: the Add Pin form in a symbol's own window. The form is the one of F9: its box comes
  ## up as it was left there (ticked), the pin put down carries the tick, and the line the
  ## session log writes for it says so.
  wfile [file join $S fs.sym] $SYM0
  xschem load [file join $S fs.sym] ; xschem origin 300 300 1 ; settle
  set log1 [expr {$HASLOG ? [file size $LOG] : 0}]
  keys_to_sheet
  xschem unselect_all
  set addpin::name {} ; catch {xschem add_symbol_pin} ; catch {addpin::open}
  set up [wait_for {winfo exists .addpin.f.overbar}]
  park .addpin
  set kept [expr {$up ? [.addpin.f.overbar instate selected] : {}}]
  type_into .addpin.f.ename _irq2
  sheet_click 100 100
  rk w:400
  rk k:Escape w:150 ; wait_for {expr {![winfo exists .addpin]}}
  xschem saveas [file join $S fs2.sym] symbol ; settle
  set sy [rfile [file join $S fs2.sym]]
  check "F15 Add Pin in a symbol's own window: the box comes up as the form was left (ticked), and the pin put down carries the attribute on the pin itself" \
    [list $up $kept [bline $sy _irq2] $COVERED $ASTRAY] {1 1 1 {} {}}
  if {!$HASLOG} {
    puts "skip: F16-2389 the session log's line of a symbol pin put down ticked (this arm keeps no session log; run with --logdir)"
  } else {
    set f [open $LOG r] ; seek $f $log1 ; set new [read $f] ; close $f
    check "F16 the session log's line of that pin ends with the word that gives the tick again" \
      [regexp -all -line {^xschem add_symbol_pin \S+ \S+ _irq2 \S+ 0 1 selected overbar$} $new] 1
  }
  xschem set_modify 0
  ## F17: the Add Pin form by the keyboard alone. Tab from the name's field goes to the
  ## direction's box, Tab again to the box `Overbar`, the space bar ticks it, Shift-Tab goes
  ## back, and a letter in the direction's box still picks the direction of that letter.
  xschem load [file join $S f.sch] ; view 1
  keys_to_sheet ; xschem unselect_all
  set addpin::name {} ; set addpin::dir input ; catch {xschem add_sch_pin} ; catch {addpin::open}
  set up [wait_for {winfo exists .addpin.f.overbar}]
  park .addpin
  if {$up && [.addpin.f.overbar instate selected]} { click_widget .addpin.f.overbar }
  set first [expr {$up ? [.addpin.f.overbar instate selected] : {}}]
  click_at .addpin.f.ename 20 8
  type_into .addpin.f.ename _nmi
  proc focus_is {w} { return [expr {[wait_for [list apply {{w} { expr {[focus] eq $w} }} $w] 2000] ? $w : "not $w but [focus]"}] }
  rk k:Tab w:200 ; set f1 [focus_is .addpin.f.edir]
  rk k:Tab w:200 ; set f2 [focus_is .addpin.f.overbar]
  rk k:space w:200 ; set ticked [expr {$up ? [.addpin.f.overbar instate selected] : {}}]
  rk k:Shift_L+Tab w:200 ; set f3 [focus_is .addpin.f.edir]
  rk t:o w:200 ; set dir $addpin::dir
  sheet_click 200 250
  set dn [dropped 1]
  rk k:Escape w:150 ; wait_for {expr {![winfo exists .addpin]}}
  set pi [inst_of _nmi]
  check "F17 Add Pin by the keyboard alone: Tab from the name's field reaches the direction's box and Tab again the box `Overbar`; the space bar ticks it; Shift-Tab goes back to the direction's box, where the letter o still picks `output`; the pin put down carries the attribute" \
    [list $up $first $f1 $f2 $ticked $f3 $dir $dn [expr {$pi >= 0 ? [ob $pi] : {no pin}}] $COVERED $ASTRAY] {1 0 .addpin.f.edir .addpin.f.overbar 1 .addpin.f.edir output 1 true {} {}}
  xschem set_modify 0
  ## F18: the form of a symbol's own pin (the key q on the pin), on the pin F15 put down
  xschem load [file join $S fs2.sym] ; xschem origin 300 300 1 ; settle
  set pn [pin_named _irq2]
  xschem unselect_all ; if {$pn >= 0} { xschem select rect 5 $pn } ; settle
  set ::gfxform_via_name 0
  keys_to_sheet
  ## this form waits for its own end inside the key that opens it, so what is done in it is
  ## set up beforehand: the form's box is asked for at short steps, and what is done in the
  ## form begins when it is on the screen; a form that stood would be closed at its bound
  set up 0 ; set lbl {} ; set shown {} ; set tabs {} ; set ::F18_done 0
  proc f18_ask {} {
    if {$::F18_done != 0} return
    if {[winfo exists .dialog.appear.overbar.ck] && [winfo viewable .dialog.appear.overbar.ck]} { uplevel #0 $::F18_steps } else { after 100 f18_ask }
  }
  set ::F18_steps {
    set up [winfo exists .dialog.appear.overbar.ck]
    catch {set lbl [.dialog.appear.overbar.ck cget -text]}
    catch {set shown $gfxform::chk(overbar)}
    if {$up} {
      ## by the keyboard: from the name's field Tab goes over the direction's box and the
      ## box `Show name` to the box `Overbar`, and the space bar takes its tick off
      click_at .dialog.appear.name.e 20 8
      foreach n {1 2 3} { rk k:Tab w:200 ; lappend tabs [focus] }
      rk k:space w:200
    }
    set okb [widget_of .dialog {Button TButton} OK]
    if {$okb ne {}} { click_mid $okb }
    set ::F18_done 1
  }
  after 100 f18_ask
  set bound [after 12000 { catch {destroy .dialog} ; set ::F18_done 2 }]
  rk k:q
  wait_for {expr {$::F18_done != 0 && ![winfo exists .dialog]}} 14000
  after cancel $bound
  set off [expr {$pn >= 0 ? [xschem getprop rect 5 $pn overbar] : {?}}]
  keys_to_sheet ; rk k:u w:200
  wait_for {expr {[pin_named _irq2] >= 0 && [xschem getprop rect 5 [pin_named _irq2] overbar] eq {true}}} 3000
  check "F18 the form of a symbol's own pin (the key q on the pin): its box `Overbar` comes up ticked for a ticked pin; Tab from the name's field goes over the direction's box and `Show name` to it; taken off with the space bar and OK pressed, the pin's attribute is gone; ONE `u` gives it back" \
    [list $up $lbl $shown $tabs $off [expr {[pin_named _irq2] >= 0 ? [xschem getprop rect 5 [pin_named _irq2] overbar] : {gone}}]] {1 Overbar 1 {.dialog.appear.dir.cb .dialog.appear.show_pinname.ck .dialog.appear.overbar.ck} {} true}
  xschem set_modify 0
  ## F19: a zoom with a label in hand, then Escape. The strips follow the zoom at a draw, and
  ## not while a thing is in hand; the give-up brings them to the zoom the hand left
  xschem load [file join $S z.sch] ; settle ; zfit
  keys_to_sheet
  lassign [zbox za] ax1 ay1 ax2 ay2
  set z0 [xschem get zoom]
  lassign [split [sheet_xy [expr {($ax1 + $ax2) / 2.0}] [expr {($ay1 + $ay2) / 2.0}]] ,] rx ry
  rk m:$rx,$ry w:200 b:1 w:300
  set sel0 [xschem get lastsel]
  rk k:m w:250 ; rk m:[expr {$rx + 25}],[expr {$ry + 15}] w:200
  set hand [expr {([xschem get ui_state] & 32) != 0}]
  rk b:4 w:300 b:4 w:300 b:4 w:300
  set z1 [xschem get zoom]
  rk k:Escape w:350
  set after [expr {[xschem get ui_state] & (32 | 64)}]
  set k [zstrip]
  xschem update_all_sym_bboxes ; set f [zstrip]
  check "F19 a ticked label taken in hand by the key m, three notches of the wheel, Escape: the strip side of the kept boxes of the three other labels and of the label itself is where a measure at this zoom has it (CONTROL the click selected the label, it was in hand, the wheel changed the zoom, the hand is empty after)" \
    [list [expr {$k eq $f}] $sel0 $hand [expr {$z1 != $z0}] $after] {1 1 1 1 0}
  xschem set_modify 0
}
catch {wm geometry . $geom0}
set ::draw_grid $grid0
catch {xschem set_modify 0}

finish
