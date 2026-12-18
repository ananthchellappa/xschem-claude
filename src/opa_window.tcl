## opa_window.tcl -- the OP Analyzer's window. It is a view of one analyzer of
## opa.tcl: it shows that analyzer's inputs and outputs and turns clicks, typing
## and the wheel into opa:: calls. Spec: doc/claude/specs/op_analyzer.md.
##
## Nothing here runs Tk when the file is sourced; every Tk call sits behind
## opaw::have_tk, so the file loads under --nogui.
##
## Layout: the device's properties on the left, a picture of the transistor in the
## middle, the operating point on the right, the environment row below, under it
## the Design row (a target, its value and the knob the tool turns to meet it), a
## status line at the bottom. The state is kept per window path, so a second window is a
## second path and nothing else.
##
## Every button, field, box and list has a tip (opaw::tip): what it does, in a
## few words, shown under the control after the pointer has rested on it, never
## over the control's own text.

namespace eval opaw {
  variable W
  array set W {}
  variable top .opa
  variable fontsize 0
}

proc opaw::have_tk {} {
  return [expr {[info commands ::toplevel] ne {} && [info commands ::winfo] ne {}}]
}

## issue 1970: `field`, when given, is the short form for the status line of the
## schematic window whose menu or key was pressed (xschem::field_say); the
## Command window keeps the whole sentence.
proc opaw::say {msg {field {}}} {
  if {[catch {xschem::notify $msg}]} { catch {puts $msg} }
  if {$field ne {}} { catch {xschem::field_say $field} }
}

proc opaw::color {role} {
  set d [dict create panel #f2f2f2 table #ffffff header #e8e8e8 accent #8b0000 \
             fieldfg #000000 found #e4ecf4 muted #606060 hot #fff4c8]
  catch {set d [dict merge $d [ase::palette]]}
  return [dict get $d $role]
}

## ---------------------------------------------------------------- entry points

## Key 7 and Tools > OP Analyzer: open on the selected transistor.
proc opaw::key {} {
  ## issue 2298: while a log is being given again the analyzer is not opened (it starts a
  ## simulator of its own): one sentence, counted by the replay door
  if {[llength [info procs ::replay_editor_held]] && [::replay_editor_held opa]} { return {} }
  set what none
  set name {}
  catch {lassign [rdw::_selected_instance] what name}
  if {$what ne {one}} {
    opaw::say "OP Analyzer: select one transistor on the schematic first, then press 7 (or Tools > OP Analyzer)." \
      {Select one transistor, then press 7 (OP Analyzer)}
    return {}
  }
  return [opaw::open_on $name]
}

## Open the window on an instance (or move it there). Returns the analyzer id, or
## {} when the device cannot be analyzed; the reason goes to the CIW.
proc opaw::open_on {inst} {
  variable W
  variable top
  if {[catch {opa::context_from_instance $inst} ctx]} {
    opaw::say "OP Analyzer: $ctx" "OP Analyzer did not open: $ctx"
    return {}
  }
  if {[info exists W($top,id)] && [opa::exists $W($top,id)]} {
    opa::destroy $W($top,id)
  }
  set id [opa::new $ctx]
  set W($top,id) $id
  opa::listen $id [list opaw::heard $top]
  if {[opaw::have_tk]} { opaw::build $top }
  opa::connect $id
  foreach n [dict get $ctx notes] { opaw::say "OP Analyzer: $n" "OP Analyzer opened; note: $n" }
  return $id
}

proc opaw::close {{w {}}} {
  variable W
  variable top
  if {$w eq {}} { set w $top }
  if {[info exists W($w,id)]} {
    catch {opa::destroy $W($w,id)}
  }
  foreach k [array names W $w,*] { unset W($k) }
  if {[opaw::have_tk] && [winfo exists $w]} { destroy $w }
}

proc opaw::id {{w {}}} {
  variable W
  variable top
  if {$w eq {}} { set w $top }
  if {[info exists W($w,id)]} { return $W($w,id) }
  return {}
}

## ----------------------------------------------------------------- the widgets

proc opaw::fonts {} {
  variable fontsize
  if {{OpaFont} ni [font names]} {
    font create OpaFont {*}[font configure TkDefaultFont]
    font create OpaBold {*}[font configure TkDefaultFont] -weight bold
    font create OpaMono {*}[font configure TkFixedFont]
  }
  if {$fontsize != 0} {
    foreach f {OpaFont OpaBold OpaMono} { font configure $f -size $fontsize }
  }
  catch {
    ttk::style configure Opa.Treeview -font OpaMono \
        -rowheight [expr {[font metrics OpaMono -linespace] + 4}]
    ttk::style configure Opa.Treeview.Heading -font OpaBold
  }
}

## aA: one size up; with Control, one size down.
proc opaw::font_step {dir} {
  variable fontsize
  variable top
  set cur [font configure OpaFont -size]
  set mag [expr {abs($cur) + $dir}]
  if {$mag < 6 || $mag > 32} {
    opaw::status_text $top "Text size: already the [expr {$dir < 0 ? {smallest} : {largest}}]."
    return 0
  }
  set fontsize [expr {$cur < 0 ? -$mag : $mag}]
  opaw::fonts
  return 1
}

## The label of a bias input: a PMOS reads VSG, VSD, VSB.
proc opaw::bias_label {ctx name} {
  if {[dict get $ctx sgn] < 0} {
    return [dict get {vgs VSG vds VSD vbs VSB id ID temp T} $name]
  }
  return [dict get {vgs VGS vds VDS vbs VBS id ID temp T} $name]
}

## How an input is written in its field.
proc opaw::field_text {kind v} {
  if {![string is double -strict $v]} { return {} }
  switch -- $kind {
    len   { return [format %.9g $v] }
    volt  { return [format %.3f $v] }
    cur   { return [opa::eng $v] }
    count { return [expr {int(round($v))}] }
    temp  { return [format %.6g $v] }
  }
  return $v
}

proc opaw::build {w} {
  variable W
  set id $W($w,id)
  set ctx [opa::ctx $id]
  opaw::fonts
  set panel [opaw::color panel]
  ## Is a window that is there as large as its content asks (nobody gave it a
  ## size by hand)? Then it is to follow its content after this too. (A size
  ## given by hand stays one though the content asks for it now: opaw::_sized.)
  set own 0
  if {[winfo exists $w]} {
    set own [expr {[winfo ismapped $w] && [winfo width $w] == [winfo reqwidth $w]
                   && [winfo height $w] == [winfo reqheight $w]
                   && !([info exists W($w,hand)] && $W($w,hand))}]
    foreach c [winfo children $w] { destroy $c }
  } else {
    toplevel $w -background $panel
    wm protocol $w WM_DELETE_WINDOW [list opaw::close $w]
    bind $w <Destroy> [list opaw::_destroyed $w %W]
    bind $w <Configure> [list opaw::_sized $w %W %w %h]
  }
  wm title $w "OP Analyzer - [dict get $ctx inst]  [string map {sky130_fd_pr__ {}} [dict get $ctx model]]"
  set W($w,fields) {}

  ## toolbar
  set tb [frame $w.tb -background $panel]
  button $tb.aa -text aA -font OpaFont -command {opaw::font_step 1}
  bind $tb.aa <Control-Button-1> {opaw::font_step -1; break}
  button $tb.up -text Up -font OpaFont -command [list opaw::row_cmd $w up]
  button $tb.down -text Down -font OpaFont -command [list opaw::row_cmd $w down]
  button $tb.add -text Add -font OpaFont -command [list opaw::row_cmd $w add]
  button $tb.del -text Delete -font OpaFont -command [list opaw::row_cmd $w delete]
  button $tb.mark -text Mark -font OpaFont -command [list opaw::do $w mark]
  button $tb.reset -text "Reset to sim" -font OpaFont -command [list opaw::do $w reset]
  button $tb.apply -text "Apply to sheet" -font OpaFont -command [list opaw::do $w apply]
  pack $tb.aa $tb.up $tb.down $tb.add $tb.del -side left -padx 2 -pady 3
  pack $tb.reset $tb.mark $tb.apply -side right -padx 2 -pady 3
  opaw::tip $tb.aa "Larger text. Ctrl+click: smaller."
  opaw::tip $tb.up "Move the selected top row up."
  opaw::tip $tb.down "Move the selected top row down."
  opaw::tip $tb.add "Bring the selected row up among the top rows."
  opaw::tip $tb.del "Take the selected row out of the top rows."
  opaw::tip $tb.mark "Copy the values shown now into the ref column."
  opaw::tip $tb.reset "Put every input, the corner and the ref column back to the simulation's."
  opaw::tip $tb.apply {} [list opaw::apply_tip $w]
  label $w.info -background $panel -foreground [opaw::color muted] -font OpaFont -anchor w
  set W($w,info) $w.info
  opaw::tip $w.info {} [list opaw::info_tip $w]

  ## body: device | picture | operating point
  set body [frame $w.body -background $panel]
  set dev [labelframe $body.dev -text Device -font OpaBold -background $panel -padx 6 -pady 4]
  set r 0
  foreach kn [dict get $ctx knobs] {
    lassign $kn name kind
    label $dev.l$r -text $name -font OpaFont -background $panel -anchor w
    opaw::field $w $dev.e$r $name
    opaw::tip $dev.e$r {} [list opaw::field_tip $w $name]
    grid $dev.l$r -row $r -column 0 -sticky w -padx {0 8} -pady 1
    grid $dev.e$r -row $r -column 1 -sticky ew -pady 1
    incr r
  }
  foreach {key text} {wl W/L wf {finger W} wt {total W}} {
    label $dev.dl$key -text $text -font OpaFont -background $panel -foreground [opaw::color muted] -anchor w
    label $dev.dv$key -text {} -font OpaMono -background $panel -foreground [opaw::color muted] -anchor e
    grid $dev.dl$key -row $r -column 0 -sticky w -padx {0 8}
    grid $dev.dv$key -row $r -column 1 -sticky e
    set W($w,derived,$key) $dev.dv$key
    incr r
  }
  grid columnconfigure $dev 1 -weight 1

  set pic [canvas $body.pic -width 210 -height 200 -background [opaw::color table] \
               -highlightthickness 1 -highlightbackground #b0b0b0]
  set W($w,pic) $pic
  opaw::draw_device $w
  opaw::tip $pic "The device, with the voltages and the current it is solved at."

  set op [frame $body.op -background $panel]
  ttk::treeview $op.tv -columns {now ref change note} -show {tree headings} -style Opa.Treeview \
      -selectmode browse -height 16 -yscrollcommand [list $op.sb set]
  $op.tv heading #0 -text {Operating point} -anchor w
  $op.tv heading now -text now -anchor e
  $op.tv heading ref -text ref -anchor e
  $op.tv heading change -text change -anchor e
  $op.tv column #0 -width 130 -stretch 1
  foreach c {now ref change} { $op.tv column $c -width 78 -anchor e -stretch 0 }
  ## What a row says beside its figures: the row of the matched pair alone has
  ## words there (opa::row_note); the column is as wide as they are, and it is
  ## the first to give way when the window is dragged narrow (opaw::fit_note).
  $op.tv heading note -text {} -anchor w
  $op.tv column note -width [opaw::note_width] -minwidth 0 -anchor w -stretch 0
  bind $op.tv <Configure> [list opaw::fit_note $w %w]
  $op.tv tag configure head -foreground [opaw::color muted]
  ## the target of the Design row, and the same when it is not met
  $op.tv tag configure target -background [opaw::color hot] -font OpaBold
  $op.tv tag configure miss -foreground [opaw::color accent]
  bind $op.tv <Button-3> [list opaw::row_menu $w %x %y %X %Y]
  scrollbar $op.sb -orient vertical -command [list $op.tv yview]
  pack $op.sb -side right -fill y
  pack $op.tv -side left -fill both -expand 1
  set W($w,tv) $op.tv
  set W($w,roworder) {}
  opaw::tip $op.tv {} [list opaw::rows_tip $w]

  grid $dev -row 0 -column 0 -sticky nsew -padx {6 3} -pady 3
  grid $pic -row 0 -column 1 -sticky n -padx 3 -pady 3
  grid $op -row 0 -column 2 -sticky nsew -padx {3 6} -pady 3
  grid columnconfigure $body 2 -weight 1
  grid rowconfigure $body 0 -weight 1

  ## environment row
  set env [labelframe $w.env -text Environment -font OpaBold -background $panel -padx 6 -pady 4]
  set W($w,drive) [dict get [opa::inputs $id] drive]
  set W($w,diode) [dict get [opa::inputs $id] diode]
  radiobutton $env.rv -text [opaw::bias_label $ctx vgs] -font OpaFont -background $panel \
      -variable ::opaw::W($w,drive) -value v -command [list opaw::do $w drive]
  opaw::field $w $env.ev vgs
  radiobutton $env.ri -text ID -font OpaFont -background $panel \
      -variable ::opaw::W($w,drive) -value i -command [list opaw::do $w drive]
  opaw::field $w $env.ei id
  label $env.ld -text [opaw::bias_label $ctx vds] -font OpaFont -background $panel
  opaw::field $w $env.ed vds
  label $env.lb -text [opaw::bias_label $ctx vbs] -font OpaFont -background $panel
  opaw::field $w $env.eb vbs
  checkbutton $env.dio -text "gate tied to drain" -font OpaFont -background $panel \
      -variable ::opaw::W($w,diode) -command [list opaw::do $w diode]
  label $env.lt -text T -font OpaFont -background $panel
  opaw::field $w $env.et temp
  label $env.lc -text corner -font OpaFont -background $panel
  ttk::combobox $env.corner -width 6 -state readonly -font OpaFont
  bind $env.corner <<ComboboxSelected>> [list opaw::do $w corner]
  set W($w,corner) $env.corner
  foreach {wdg name} [list $env.ev vgs $env.ei id $env.ed vds $env.eb vbs $env.et temp] {
    opaw::tip $wdg {} [list opaw::field_tip $w $name]
  }
  opaw::tip $env.rv "You set [opaw::bias_label $ctx vgs]; ID is found."
  opaw::tip $env.ri "You set ID; [opaw::bias_label $ctx vgs] is found."
  opaw::tip $env.dio "[opaw::bias_label $ctx vds] follows [opaw::bias_label $ctx vgs], as on a diode-connected device."
  opaw::tip $env.corner "The model corner the device is solved in."
  ## what is switched off while the models load
  set W($w,envctl) [list $env.rv $env.ri $env.dio]
  set col 0
  foreach wdg [list $env.rv $env.ev $env.ri $env.ei $env.ld $env.ed $env.lb $env.eb $env.dio $env.lt $env.et $env.lc $env.corner] {
    grid $wdg -row 0 -column $col -sticky w -padx 3
    incr col
  }

  entry $w.status -font OpaFont -relief flat -readonlybackground $panel -state readonly \
      -textvariable ::opaw::W($w,status) -highlightthickness 0
  set W($w,status) {}
  opaw::tip $w.status "What the analyzer did last, or why it refused. The text can be selected and copied."

  set dz [opaw::build_design $w]

  pack $tb -side top -fill x -padx 4
  pack $w.info -side top -fill x -padx 8
  pack $w.status -side bottom -fill x -padx 8 -pady {0 4}
  pack $dz -side bottom -fill x -padx 6 -pady {0 3}
  pack $env -side bottom -fill x -padx 6 -pady 3
  pack $body -side top -fill both -expand 1

  opaw::refresh_all $w
  catch {raise_toplevel $w}
  ## raise_toplevel writes the size a mapped window has back as a size given
  ## to it, and a window with a given size no longer follows its content (the
  ## font button then changed the text and not the window). A window that had
  ## its content's size gets it back as its own; the place stays. One that is
  ## not as large as its content asks keeps the written size, both directions
  ## of it: a size given by hand in both stays, as it does at the font button;
  ## a window given ONE direction by hand (a drag of one edge) followed its
  ## content in the other until now and no longer does (issue 2338, Limits).
  ## (The new content's size is worked out first, while the written size still
  ## holds: given back before that, the window was a strip for a moment.)
  if {$own} {
    update idletasks
    if {[winfo exists $w]} { catch {wm geometry $w {}} }
  }
}

## Did the window's last change of size give it what its content asked? One
## that did not was given by hand (a drag of an edge, a size written to the
## window), and that is remembered: the table asks for the width it has as soon
## as a style of the toolkit is set anywhere in the program, so a window
## dragged wider is later as large as its content asks, and it lost its width
## at the next Tools > OP Analyzer.
proc opaw::_sized {w which width height} {
  variable W
  if {$which ne $w || ([info exists W($w,size)] && $W($w,size) eq "$width $height")} { return }
  set W($w,size) "$width $height"
  set W($w,hand) [expr {$width != [winfo reqwidth $w] || $height != [winfo reqheight $w]}]
}

proc opaw::_destroyed {w which} {
  variable W
  if {$which ne $w} { return }
  if {[info exists W($w,id)]} { catch {opa::destroy $W($w,id)} }
  foreach k [array names W $w,*] { unset W($k) }
}

## One input field. The wheel and the arrow keys act on it only while it has the
## keyboard focus (a click puts it there), and only while the quantity is given.
## What is typed is taken on Return and when the focus leaves the field; Escape
## puts the engine's value back. The field named `@target` is the value of the
## Design row's target: no input of the engine, and a field like the others.
proc opaw::field {w e name} {
  variable W
  entry $e -width 9 -font OpaMono -justify right -background [opaw::color table] \
      -readonlybackground [opaw::color found] -disabledbackground [opaw::color panel]
  lappend W($w,fields) $name
  set W($w,entry,$name) $e
  ## The text the window last wrote into the field. A field whose text differs
  ## from it holds something the user typed and has not committed yet.
  set W($w,shown,$name) {}
  bind $e <Return> [list opaw::commit $w $name]
  bind $e <KP_Enter> [list opaw::commit $w $name]
  bind $e <FocusOut> [list opaw::commit $w $name]
  bind $e <Escape> [list opaw::put $w $name]
  bind $e <FocusIn> [list opaw::focused $w $name]
  foreach {ev n} {Button-4 1 Button-5 -1 Up 1 Down -1} {
    bind $e <$ev> "[list opaw::wheel $w $name $n normal]; break"
    bind $e <Shift-$ev> "[list opaw::wheel $w $name $n fast]; break"
    bind $e <Control-$ev> "[list opaw::wheel $w $name $n fine]; break"
  }
  if {$name ne {@target}} { bind $e <Button-3> [list opaw::field_menu $w $name %X %Y] }
  bind $e <MouseWheel> "[list opaw::wheel $w $name] \[expr {%D > 0 ? 1 : -1}\] normal; break"
  bind $e <Shift-MouseWheel> "[list opaw::wheel $w $name] \[expr {%D > 0 ? 1 : -1}\] fast; break"
  bind $e <Control-MouseWheel> "[list opaw::wheel $w $name] \[expr {%D > 0 ? 1 : -1}\] fine; break"
  return $e
}

## Does the field hold text the user typed and has not committed?
proc opaw::typed {w name} {
  variable W
  if {![info exists W($w,entry,$name)]} { return 0 }
  set e $W($w,entry,$name)
  return [expr {[$e cget -state] eq {normal} && [$e get] ne $W($w,shown,$name)}]
}

## What a field is called on the window: VSD on a PMOS, not vds.
proc opaw::field_label {w name} {
  variable W
  if {$name eq {@target}} { return target }
  if {$name in {vgs vds vbs id temp}} { return [opaw::bias_label [opa::ctx $W($w,id)] $name] }
  return $name
}

## Can the user set what this field holds right now?
proc opaw::settable {w name} {
  variable W
  set id $W($w,id)
  if {$name eq {@target}} {
    return [expr {[dict get [opa::design $id] on] && ![llength [opa::design_pending $id]]}]
  }
  return [opa::is_given $id $name]
}

## Write the engine's value into a field, whatever was typed there, and set
## whether the field can be typed into.
proc opaw::put {w name} {
  variable W
  if {![info exists W($w,id)] || ![info exists W($w,entry,$name)]} { return }
  set id $W($w,id)
  set e $W($w,entry,$name)
  if {$name eq {@target}} {
    ## The value asked for while design mode is on; while it is off, what the
    ## row holds now, which is where the target would start.
    set d [opa::design $id]
    if {[dict get $d on] && ![llength [opa::design_pending $id]]} {
      set text [opa::target_text [opa::output_kind [dict get $d target]] [dict get $d value]]
    } else {
      set t {}
      if {[info exists W($w,dz_target)]} { set t $W($w,dz_target) }
      set text {}
      if {$t ne {} && [dict exists [opa::outputs $id] $t]} {
        set text [opa::target_text [opa::output_kind $t] [dict get [opa::outputs $id] $t]]
      }
    }
  } else {
    set text [opaw::field_text [opa::input_kind $id $name] [dict get [opa::inputs $id] $name]]
  }
  $e configure -state normal
  if {[$e get] ne $text} {
    $e delete 0 end
    $e insert 0 $text
  }
  set W($w,shown,$name) $text
  if {[opa::state $id] ne {ready}} {
    $e configure -state disabled
  } elseif {$name eq {@target}} {
    ## (also off while another target waits for a solve to end: the value in
    ## force is the one of the target before)
    if {![opaw::settable $w $name]} { $e configure -state disabled }
  } elseif {![opa::is_given $id $name]} {
    $e configure -state readonly
  }
}

proc opaw::focused {w name} {
  variable W
  if {![info exists W($w,entry,$name)]} { return }
  catch {$W($w,entry,$name) selection range 0 end}
}

## Take what was typed. A text that is not a number is refused in the status
## line, under the name the field has on the window, and the field goes back to
## the engine's value. Returns none (nothing was typed), taken or refused.
proc opaw::commit {w name} {
  variable W
  if {![info exists W($w,id)] || ![opaw::typed $w $name]} { return none }
  set id $W($w,id)
  set text [$W($w,entry,$name) get]
  set how taken
  if {$name eq {@target}} {
    if {[catch {opa::parse $text} v]} {
      opaw::status_text $w "target: $v"
      set how refused
    } elseif {[catch {opa::set_target $id $v} note]} {
      opaw::status_text $w "target: $note"
      set how refused
    }
  } elseif {[catch {opa::parse_input $id $name $text} pv]} {
    opaw::status_text $w "[opaw::field_label $w $name]: $pv"
    set how refused
  } else {
    ## (a size typed in metres, 4u, is read as the 4 the sheet would write)
    lassign $pv v said
    if {[catch {opa::set_input $id $name $v $said} note]} {
      opaw::status_text $w "[opaw::field_label $w $name]: $note"
      set how refused
    }
  }
  opaw::put $w $name
  return $how
}

proc opaw::wheel {w name notches mode} {
  variable W
  if {![info exists W($w,id)]} { return }
  set id $W($w,id)
  set e $W($w,entry,$name)
  if {[opaw::have_tk] && [focus] ne $e} { return }
  if {![opaw::settable $w $name] || [opa::state $id] ne {ready}} { return }
  ## The step starts from the engine's value; text typed and not committed goes.
  opaw::put $w $name
  if {$name eq {@target}} {
    if {[catch {opa::step_target $id $notches $mode} e]} { opaw::status_text $w "target: $e" }
  } else {
    catch {opa::step $id $name $notches $mode}
  }
}

## ------------------------------------------------------------------- tips

## A tip on a control: `text`, or, when `cmd` is given, what that command
## answers when the tip is shown (a field's tip says whether the field is the
## user's or found). The tip hangs off a bind tag of its own, put FIRST among
## the control's. So nothing the control binds is replaced (a field keeps its
## own <FocusOut>, which is how typed text is taken), and nothing the control
## binds keeps an event from the tip: a field's wheel and arrow keys end in
## `break`, and the tip must still go when the wheel turns.
proc opaw::tip {wdg text {cmd {}}} {
  variable W
  if {![opaw::have_tk] || ![winfo exists $wdg]} { return }
  set W(tip,$wdg) $text
  set W(tipcmd,$wdg) $cmd
  if {{OpawTip} ni [bindtags $wdg]} { bindtags $wdg [linsert [bindtags $wdg] 0 OpawTip] }
  if {[bind OpawTip <Enter>] eq {}} {
    bind OpawTip <Enter> {opaw::tip_arm %W}
    bind OpawTip <Leave> {opaw::tip_off %W}
    bind OpawTip <ButtonPress> {opaw::tip_off %W}
    bind OpawTip <KeyPress> {opaw::tip_off %W}
    bind OpawTip <MouseWheel> {opaw::tip_off %W}
    bind OpawTip <Unmap> {opaw::tip_off %W}
    bind OpawTip <Destroy> {opaw::tip_forget %W}
  }
}

## Name the control that stands under `wdg` in its window: the first thing a
## tip of `wdg` must not lie over. A tip that fits in the room before it goes
## under `wdg` as every tip does; a taller one goes beside the window
## (opaw::tip_place).
proc opaw::tip_under {wdg under} {
  variable W
  set W(tipunder,$wdg) $under
}

## Does this control have a tip?
proc opaw::has_tip {wdg} {
  variable W
  return [expr {[info exists W(tip,$wdg)] && {OpawTip} in [bindtags $wdg]}]
}

## The text of a control's tip right now, or {}.
proc opaw::tip_text {wdg} {
  variable W
  if {![info exists W(tip,$wdg)]} { return {} }
  if {[info exists W(tipcmd,$wdg)] && $W(tipcmd,$wdg) ne {}} {
    if {[catch {uplevel #0 $W(tipcmd,$wdg)} text]} { return {} }
    return $text
  }
  return $W(tip,$wdg)
}

namespace eval opaw {
  ## How long the pointer rests on a control before its tip shows, in ms.
  variable tip_delay 700
  ## How long a tip then stays while the pointer still rests there, in ms. A tip
  ## on a large control (the operating point) would otherwise lie over the row
  ## under it for as long as the user reads the numbers.
  variable tip_linger 8000
  ## The one tip window, and the control it is up for ({} when there is none).
  variable tip_win .opaw_tip
  variable tip_for {}
}

## The pointer has come to a control: its tip shows after the pointer has
## rested there. An <Enter> that a right-click menu's closing brings is no
## arrival: the pointer is where it was, and the user reads what the menu's
## entry answered (opaw::tip_after_menu).
proc opaw::tip_arm {wdg args} {
  variable W
  variable tip_delay
  opaw::tip_off $wdg
  if {[opaw::tip_after_menu $wdg]} { return }
  set W(tipafter,$wdg) [after $tip_delay [list opaw::tip_show $wdg]]
}

## A right-click menu of the window is up (opaw::row_menu, opaw::field_menu):
## the <Enter> its closing brings arms no tip.
proc opaw::tip_menu {m} {
  variable W
  if {[opaw::have_tk] && [winfo exists $m] && [winfo ismapped $m]} {
    set W(tipmenu) $m
    unset -nocomplain W(tipmenugone) W(tipmenuat)
    bind $m <Unmap> [list opaw::tip_menu_gone $m]
  }
}

## The menu has gone: when, and which control the pointer is on now. That
## control is the one the menu's going brings an <Enter>.
proc opaw::tip_menu_gone {m} {
  variable W
  if {![info exists W(tipmenu)] || $W(tipmenu) ne $m || [info exists W(tipmenugone)]} { return }
  set W(tipmenugone) [clock milliseconds]
  set W(tipmenuat) {}
  catch { set W(tipmenuat) [winfo containing {*}[winfo pointerxy .]] }
}

## Is this <Enter> of `wdg` one that a right-click menu of the window brought
## (issue 2315)? While the menu is up, every one. When it has gone, the
## control the pointer was on at that moment gets one <Enter> where the
## pointer was on the menu, and two or three, of the kind that ends a grab,
## where it was beside the menu: those, for `tip_menu_wait` after the menu's
## going. An <Enter> of another control, and any <Enter> later than that, is
## the pointer's own. (So is every <Enter> after the list of a box has
## closed: no menu of the window was up.)
namespace eval opaw { variable tip_menu_wait 500 }

proc opaw::tip_after_menu {wdg} {
  variable W
  variable tip_menu_wait
  if {![info exists W(tipmenu)]} { return 0 }
  if {[opaw::have_tk] && [winfo exists $W(tipmenu)] && [winfo ismapped $W(tipmenu)]} { return 1 }
  opaw::tip_menu_gone $W(tipmenu)
  if {[clock milliseconds] - $W(tipmenugone) > $tip_menu_wait} {
    unset -nocomplain W(tipmenu) W(tipmenugone) W(tipmenuat)
    return 0
  }
  return [expr {$wdg eq $W(tipmenuat)}]
}

## Where a tip of tw x th goes for a control at (x, y) of w x h on a screen of
## sw x sh: {x y side}. Under the control; above it where the screen has no room
## below; moved left where it would run off the right edge. Never over the
## control, so its own text stays readable. Pure.
## `free` is the room under the control before the next control begins (-1:
## not known) and (bx, bw) the window's left edge and width. A tip taller than
## that room goes to the first of these places that holds it WHOLE ON THE
## SCREEN: beside the window, level with the control's top, right of it or
## else left of it, so that it lies over nothing of the window (issue 2282:
## the operating point's tip grew and lay over the Design row); above the
## control (issue 2315: a screen 1366 wide has room beside the window only at
## its edges); under the control. Where none of them holds it (a control a
## little under the screen's top on a low screen), the tip is moved onto the
## screen and lies over one end of the control: the end it takes less of,
## unless it would then lie over the row the pointer is on (`ky`, `kh`: that
## row's top and height on the screen; -1: not known), which stays free: the
## other end then. A tip taller than half the screen can lie over that row at
## both ends: it goes sideways off the pointer (`px`) where the screen has the
## room.
proc opaw::tip_place {x y w h tw th sw sh {free -1} {bx 0} {bw 0} {px -1} {ky -1} {kh 0}} {
  set gap 3
  if {$free >= 0 && $th + $gap > $free} {
    set ty $y
    if {$ty + $th > $sh} { set ty [expr {$sh - $th}] }
    if {$ty < 0} { set ty 0 }
    if {$bx + $bw + $gap + $tw <= $sw} { return [list [expr {$bx + $bw + $gap}] $ty right] }
    if {$bx - $gap - $tw >= 0} { return [list [expr {$bx - $gap - $tw}] $ty left] }
    set tx $x
    if {$tx + $tw > $sw} { set tx [expr {$sw - $tw}] }
    if {$tx < 0} { set tx 0 }
    if {$y - $gap - $th >= 0} { return [list $tx [expr {$y - $gap - $th}] above] }
    if {$y + $h + $gap + $th <= $sh} { return [list $tx [expr {$y + $h + $gap}] below] }
    ## onto the screen: its lower edge on the screen's (over the control's
    ## lower end), or its top on the screen's (over the control's upper end)
    set low [expr {$sh - $th}]
    if {$low < 0} { set low 0 }
    set ends [list [list $low low] [list 0 high]]
    if {$th - $y < $y + $h - $low} { set ends [lreverse $ends] }
    foreach e $ends {
      lassign $e ty side
      if {$ky < 0 || $ty + $th <= $ky || $ty >= $ky + $kh} { return [list $tx $ty $side] }
    }
    lassign [lindex $ends 0] ty side
    set off 16
    if {$px >= 0 && $px + $off + $tw <= $sw} { return [list [expr {$px + $off}] $ty $side] }
    if {$px >= 0 && $px - $off - $tw >= 0} { return [list [expr {$px - $off - $tw}] $ty $side] }
    return [list $tx $ty $side]
  }
  set side below
  set ty [expr {$y + $h + $gap}]
  if {$ty + $th > $sh && $y - $gap - $th >= 0} {
    set side above
    set ty [expr {$y - $gap - $th}]
  }
  set tx $x
  if {$tx + $tw > $sw} { set tx [expr {$sw - $tw}] }
  if {$tx < 0} { set tx 0 }
  return [list $tx $ty $side]
}

## Show the tip: a small window of its own in the window's font, so it grows
## with the aA button, placed by opaw::tip_place.
proc opaw::tip_show {wdg} {
  variable W
  variable tip_win
  variable tip_for
  variable tip_linger
  unset -nocomplain W(tipafter,$wdg)
  if {![winfo exists $wdg] || ![winfo viewable $wdg]} { return }
  set text [opaw::tip_text $wdg]
  if {$text eq {}} { return }
  catch {destroy $tip_win}
  toplevel $tip_win -background #404040 -padx 1 -pady 1
  wm overrideredirect $tip_win 1
  label $tip_win.l -text $text -font OpaFont -justify left -background #ffffdd -foreground #000000 \
      -padx 5 -pady 2 -wraplength [expr {46 * [font measure OpaFont 0]}]
  pack $tip_win.l
  ## (the label knows its size as soon as it is made; the border is 1 each side)
  set tw [expr {[winfo reqwidth $tip_win.l] + 2}]
  set th [expr {[winfo reqheight $tip_win.l] + 2}]
  ## the room under the control, where opaw::tip_under named what stands there
  set free -1
  set bx 0
  set bw 0
  if {[info exists W(tipunder,$wdg)] && [winfo exists $W(tipunder,$wdg)] && [winfo viewable $W(tipunder,$wdg)]} {
    set free [expr {[winfo rooty $W(tipunder,$wdg)] - [winfo rooty $wdg] - [winfo height $wdg]}]
    if {$free < 0} { set free 0 }
    set top [winfo toplevel $wdg]
    set bx [winfo rootx $top]
    set bw [winfo width $top]
  }
  ## the pointer, where it is on the control, and the row it is on (a table's)
  set px -1
  set ky -1
  set kh 0
  lassign [winfo pointerxy $wdg] qx qy
  set rx [winfo rootx $wdg]
  set ry [winfo rooty $wdg]
  if {$qx >= $rx && $qx < $rx + [winfo width $wdg] && $qy >= $ry && $qy < $ry + [winfo height $wdg]} {
    set px $qx
    set ky $qy
    set kh 1
    catch {
      lassign [$wdg bbox [$wdg identify item [expr {$qx - $rx}] [expr {$qy - $ry}]]] ix iy iw ih
      if {$ih ne {}} { set ky [expr {$ry + $iy}]; set kh $ih }
    }
  }
  lassign [opaw::tip_place $rx $ry [winfo width $wdg] [winfo height $wdg] \
             $tw $th [winfo screenwidth $wdg] [winfo screenheight $wdg] $free $bx $bw $px $ky $kh] x y
  wm geometry $tip_win +$x+$y
  set tip_for $wdg
  set W(tiphide) [after $tip_linger [list opaw::tip_off $wdg]]
}

## The control the tip is up for, or {}.
proc opaw::tip_now {} {
  variable tip_win
  variable tip_for
  if {$tip_for ne {} && [winfo exists $tip_win]} { return $tip_for }
  return {}
}

proc opaw::tip_off {wdg} {
  variable W
  variable tip_win
  variable tip_for
  if {[info exists W(tipafter,$wdg)]} {
    catch {after cancel $W(tipafter,$wdg)}
    unset W(tipafter,$wdg)
  }
  if {[info exists W(tiphide)]} {
    catch {after cancel $W(tiphide)}
    unset W(tiphide)
  }
  catch {destroy $tip_win}
  set tip_for {}
}

proc opaw::tip_forget {wdg} {
  variable W
  opaw::tip_off $wdg
  ## (a control goes when its window is closed or built again: a menu that was
  ## up there holds no <Enter> back in the next window)
  unset -nocomplain W(tip,$wdg) W(tipcmd,$wdg) W(tipunder,$wdg) W(tipmenu) W(tipmenugone) W(tipmenuat)
}

## The info line's tip: what its mark `(one random draw)` stands for (the
## sentence of opa::mm_note); nothing in a corner that has no mark.
proc opaw::info_tip {w} {
  variable W
  if {![info exists W($w,id)]} { return {} }
  set drawn [lindex [opa::mm_note $W($w,id)] 2]
  if {$drawn eq {}} { return {} }
  return "$drawn."
}

## What a field's tip says: how to set it while it is the user's, and why it
## cannot be typed into while it is found, or while the analyzer is not ready.
proc opaw::field_tip {w name} {
  variable W
  if {![info exists W($w,id)]} { return {} }
  set id $W($w,id)
  set lab [opaw::field_label $w $name]
  set what [expr {$name eq {@target} ? {The target's value} : $lab}]
  switch -- [opa::state $id] {
    ready {}
    loading { return "$what: the models are loading." }
    failed { return "$what: the analyzer has stopped (the status line says why).\nReset to sim starts it again." }
    default { return "$what: the analyzer has not started." }
  }
  if {$name eq {@target}} {
    if {[opaw::settable $w $name]} {
      return "The value wanted for the target row.\nType it and press Return, or click here and turn the wheel (Shift: fast, Ctrl: fine)."
    }
    return "The value the target row would start from. Tick Target to set it."
  }
  set d [opa::design $id]
  if {[dict get $d on] && $name eq {L} && [opa::design_knob $id] eq {W*L}} {
    return "$lab follows W: the knob of the Design row is W*L, so the tool finds both, at the W/L they had.\nUntick Target, or choose another knob, to set it yourself."
  }
  if {[dict get $d on] && [dict get $d knob] eq $name} {
    return "$lab is the knob of the Design row: the tool finds it.\nUntick Target to set it yourself."
  }
  if {![opa::is_given $id $name]} {
    if {$name eq {vds}} { return "$lab follows [opaw::field_label $w vgs]: the gate is tied to the drain." }
    set other [expr {$name eq {id} ? {vgs} : {id}}]
    set olab [opaw::field_label $w $other]
    if {[dict get $d on] && [dict get $d knob] eq $other} {
      return "$lab is found from $olab, and $olab is the knob of the Design row.\nChoose another knob there to set $lab yourself."
    }
    return "$lab is found from $olab. Select it on the left to set it."
  }
  set how "Type a value and press Return, or click here and turn the wheel (Shift: fast, Ctrl: fine)."
  switch -- [opa::input_kind $id $name] {
    len   { return "$lab, in the sheet's unit (a size typed as 4u is read as 4).\n$how" }
    count { return "$lab, a whole number.\n$how" }
    cur   { return "$lab, in amperes: 4u is 4 microamperes.\n$how" }
    volt  { return "$lab, in volts.\n$how" }
    temp  { return "The temperature, in degrees Celsius.\n$how" }
  }
  return $how
}

## What the Apply to sheet button's tip says: what it would do right now.
proc opaw::apply_tip {w} {
  variable W
  if {![info exists W($w,id)]} { return {} }
  set id $W($w,id)
  set inst [dict get [opa::ctx $id] inst]
  switch -- [opa::state $id] {
    ready { return "Write the sizes shown here to $inst on the schematic.\nOne undo there (u) takes it back." }
    loading { return "Apply to sheet: the models are loading. It writes when they have." }
    failed { return "Apply to sheet: the analyzer has stopped, so there is no solved device to write.\nReset to sim starts it again." }
  }
  return "Apply to sheet: the analyzer has not started."
}

## ---------------------------------------------------------- Apply to sheet

namespace eval opaw {
  ## How long Apply to sheet waits for the solve of what was just typed, in ms.
  variable apply_wait_ms 20000
  ## How long after the press that stopped a search the Design row's button,
  ## which then reads Search, cannot be pressed: the second press of a double
  ## click must not start the search again.
  variable stop_guard_ms 400
}

## Write the sizes to the schematic and say what was done, in one sentence for
## the status line (the CIW gets a fuller one, where the change of the schematic
## is told). {} when the window was closed meanwhile.
proc opaw::apply_text {w} {
  variable W
  variable apply_wait_ms
  set id $W($w,id)
  set inst [dict get [opa::ctx $id] inst]
  ## What is typed in a field and not yet taken is part of what the window
  ## shows: it is taken first. A text that is refused stops the Apply.
  set took [dict create]
  foreach name $W($w,fields) {
    switch -- [opaw::commit $w $name] {
      refused { return "Apply to sheet: nothing was written. $W($w,status)" }
      taken { if {$name ne {@target}} { dict set took $name [dict get [opa::inputs $id] $name] } }
    }
  }
  ## It is solved before it is written (and a search of the Design row has
  ## ended): what goes on the sheet is a device whose numbers the window shows.
  if {[opa::state $id] eq {ready}} {
    set st [opa::wait $id $apply_wait_ms]
    if {![info exists W($w,id)] || ![opa::exists $id]} { return {} }
    if {$st eq {timeout}} {
      return "Apply to sheet: nothing was written. The solve has not ended after [expr {$apply_wait_ms / 1000}] s: press it again when it has."
    }
    ## Stop pressed while this waited for the search: the size the stop left is
    ## one the user has not seen yet, and it is not written unasked.
    if {[info exists W($w,apply_off)]} {
      return "Apply to sheet: nothing was written. The search was stopped while Apply waited for it: press Apply to sheet again to write what the window shows now."
    }
  }
  ## A size this Apply took from a field and the engine then put back (the
  ## models have no device of that size) is said: it is not what gets written.
  set tail {}
  dict for {name v} $took {
    set now [dict get [opa::inputs $id] $name]
    if {abs($now - $v) > 1e-9 * (abs($now) + abs($v))} {
      set kind [opa::input_kind $id $name]
      append tail " [opaw::field_label $w $name] = [opaw::field_text $kind $v] could not be solved and is [opaw::field_text $kind $now] again."
    }
  }
  ## ...and so is a device that has no operating point with these inputs: the
  ## sizes are written all the same, and the window shows no numbers for them.
  if {![dict size [opa::outputs $id]]} {
    append tail " No operating point with these inputs ([opa::status $id])."
  }
  if {[catch {opa::apply_to_sheet $id} plan]} { return "Apply to sheet: $plan" }
  ## A size the schematic's limit corrected is solved again at the sheet's
  ## value before the sentence is made: it then says what the window holds,
  ## and no later solve takes it off the status line.
  if {[llength [dict get $plan limited]] && [opa::state $id] eq {ready}} {
    opa::wait $id $apply_wait_ms
    if {![info exists W($w,id)] || ![opa::exists $id]} { return {} }
  }
  set did {}
  set long {}
  foreach {name text} [dict get $plan changes] {
    set was [dict get [dict get $plan was] $name]
    set lim {}
    if {[dict exists [dict get $plan limited] $name]} {
      ## (the window takes the sheet's value where it can; where it cannot, say so)
      set lim " (the schematic's limit)"
      set now [dict get [opa::inputs $id] $name]
      if {abs($now - $text) > 1e-9 * (abs($now) + abs($text))} {
        set lim " (the schematic's limit; the window holds [opaw::field_text [opa::input_kind $id $name] $now])"
      }
    }
    lappend did "$name $was -> $text$lim"
    lappend long "$name = $text$lim (was $was)"
  }
  set kept {}
  foreach {name text} [dict get $plan kept] {
    lappend kept "$name is '$text' on the sheet, a name, and was left"
  }
  ## a size the schematic's own limit keeps away from the window's value
  set held {}
  foreach {name text} [dict get $plan held] {
    lappend held "$name stays $text on the sheet, the schematic's limit for the [opaw::field_text [opa::input_kind $id $name] [dict get [opa::inputs $id] $name]] here"
  }
  if {![llength $did]} {
    if {[llength $kept]} { return "Apply to sheet: nothing was written. [join $kept {; }]: change that name's value instead.$tail" }
    if {[llength $held]} { return "Apply to sheet: nothing was written. [join $held {; }].$tail" }
    return "Apply to sheet: $inst already has these sizes.$tail"
  }
  ## A target of the Design row that was not met is said with it: the sizes
  ## written are then not the ones that give the value asked for.
  if {[llength $kept]} { append tail " [join $kept {; }]." }
  if {[llength $held]} { append tail " [join $held {; }]." }
  lassign [opaw::design_verdict $id] verdict miss
  if {$miss} { append tail " Design: [opa::label [dict get [opa::design $id] target]] $verdict." }
  opaw::say "OP Analyzer: $inst on the sheet now has [join $long {, }]. One undo there (u) takes it back; run the simulation again to see it there.$tail" \
    "u on the sheet takes it back: $inst now has [join $long {, }] (OP Analyzer, Apply to sheet)"
  return "$inst on the sheet: [join $did {, }]. One undo there (u) takes it back.$tail"
}

## The toolbar, the environment controls and the Design row.
proc opaw::do {w what} {
  variable W
  if {![info exists W($w,id)]} { return }
  set id $W($w,id)
  switch -- $what {
    mark   { opa::mark $id; opaw::status_text $w "the reference column now holds these values" }
    apply  {
      ## Apply waits for a solve in the event loop: a second press meanwhile
      ## does nothing.
      if {[info exists W($w,applying)]} { return }
      set W($w,applying) 1
      unset -nocomplain W($w,apply_off)
      set rc [catch {opaw::apply_text $w} msg]
      unset -nocomplain W($w,applying) W($w,apply_off)
      ## (closed, or moved to another transistor, while it waited: that Apply
      ## is over, and the window that is there now gets no word of it)
      if {![info exists W($w,id)] || $W($w,id) ne $id} { return }
      if {$rc} { set msg "Apply to sheet: $msg" }
      if {$msg ne {}} { opaw::status_text $w $msg }
    }
    reset  {
      opa::reset $id
      ## every field shows the opening value again, typed text included
      foreach name $W($w,fields) { opaw::put $w $name }
    }
    drive  {
      ## Refused while VGS or ID is the knob of the Design row.
      if {[catch {opa::set_drive $id $W($w,drive)} e]} {
        opaw::status_text $w $e
        set W($w,drive) [dict get [opa::inputs $id] drive]
      }
    }
    diode  {
      if {[catch {opa::set_diode $id $W($w,diode)} e]} {
        opaw::status_text $w $e
        set W($w,diode) [dict get [opa::inputs $id] diode]
      }
    }
    corner {
      set sec [$W($w,corner) get]
      if {$sec ne {} && $sec ne [dict get [opa::ctx $id] corner]} {
        if {[catch {opa::set_corner $id $sec} e]} { opaw::status_text $w $e }
      }
    }
    design {
      if {$W($w,dzon)} {
        ## (what was asked for before and still waits is replaced by this)
        opa::design_drop_pending $id
        if {[catch {opa::design_on $id $W($w,dz_target) $W($w,dz_knob)} e]} {
          opaw::status_text $w $e
        }
        opaw::refresh_design $w
      } else {
        opa::design_off $id
      }
    }
    stop {
      ## The Design row's button: Stop while a search is under way, Search after
      ## the user stopped one.
      lassign [opaw::stop_button $id $w] word state
      if {$state ne {normal}} { return }
      if {$word eq {Stop}} {
        if {[opa::design_stop $id]} {
          ## A second press that comes with the first (a double click) is not a
          ## wish to search again: Search can be pressed a moment later.
          set W($w,stop_ms) [clock milliseconds]
          after [expr {$::opaw::stop_guard_ms + 20}] [list opaw::refresh_design $w]
          ## An Apply to sheet that waits for this search is called off with it.
          if {[info exists W($w,applying)]} { set W($w,apply_off) 1 }
        }
      } else {
        ## What is typed as the target's value and not yet taken is what is to be
        ## searched for (a press of the button does not take the focus from the
        ## field). Another value starts the search by itself.
        if {[opaw::commit $w @target] eq {refused}} { return }
        if {[dict get [opa::design $id] how] eq {halt}} {
          if {[catch {opa::design_again $id} e]} { opaw::status_text $w $e }
        }
      }
      opaw::refresh_design $w
    }
    target {
      ## Another row as the target: it starts at the value it holds now.
      set i [$W($w,dz).target current]
      if {$i < 0} { return }
      set W($w,dz_target) [lindex $W($w,dz_tnames) $i]
      if {[dict get [opa::design $id] on] || [llength [opa::design_pending $id]]} {
        opa::design_drop_pending $id
        if {[catch {opa::design_on $id $W($w,dz_target) $W($w,dz_knob)} e]} { opaw::status_text $w $e }
      }
      opaw::refresh_design $w
    }
    knob {
      set i [$W($w,dz).knob current]
      if {$i < 0} { return }
      opaw::use_as_knob $w [lindex $W($w,dz_knames) $i]
    }
  }
}

## Up, Down, Add and Delete act on the selected row of the right column.
proc opaw::row_cmd {w what} {
  variable W
  if {![info exists W($w,id)]} { return }
  set id $W($w,id)
  set name {}
  if {[opaw::have_tk]} { set name [lindex [$W($w,tv) selection] 0] }
  if {[info exists W($w,selected)] && $name eq {}} { set name $W($w,selected) }
  if {$name eq {} || [string match head* $name]} {
    opaw::status_text $w "select a row of the operating point first"
    return 0
  }
  switch -- $what {
    up     { set ok [opa::row_move $id $name -1] }
    down   { set ok [opa::row_move $id $name 1] }
    add    { set ok [opa::row_add $id $name] }
    delete { set ok [opa::row_delete $id $name] }
  }
  if {!$ok} {
    opaw::status_text $w [dict get {
      up "that row is already the first of the top rows, or is not one of them (Add brings it up)"
      down "that row is already the last of the top rows, or is not one of them (Add brings it up)"
      add "that row is already one of the top rows"
      delete "that row is not one of the top rows"} $what]
  } elseif {[opaw::have_tk]} {
    catch {$W($w,tv) selection set $name; $W($w,tv) see $name}
  }
  return $ok
}

## ------------------------------------------------------------- engine -> view

proc opaw::heard {w id what} {
  variable W
  if {![info exists W($w,id)] || $W($w,id) ne $id} { return }
  if {$what eq {status}} { set W($w,status) [opa::status $id] }
  if {![opaw::have_tk] || ![winfo exists $w]} { return }
  switch -- $what {
    inputs  { opaw::refresh_inputs $w }
    outputs { opaw::refresh_rows $w; opaw::refresh_design $w }
    state   { opaw::refresh_inputs $w; opaw::refresh_info $w }
    design  { opaw::refresh_design $w; opaw::refresh_rows $w }
  }
}

proc opaw::status_text {w text} {
  variable W
  set W($w,status) $text
}

proc opaw::refresh_all {w} {
  opaw::refresh_info $w
  opaw::refresh_inputs $w
  opaw::refresh_rows $w
  opaw::refresh_design $w
}

proc opaw::refresh_info {w} {
  variable W
  set id $W($w,id)
  set ctx [opa::ctx $id]
  set parts {}
  set corner [dict get $ctx corner]
  ## (a corner in which the model draws its mismatch or its process terms: a
  ## mark beside its name; the sentence is the info line's tip, opaw::info_tip)
  if {[lindex [opa::mm_note $id] 2] ne {}} { set corner [string trim "$corner (one random draw)"] }
  if {$corner ne {}} { lappend parts $corner }
  lappend parts "[opaw::field_text temp [dict get [opa::inputs $id] temp]] C"
  lappend parts "[file tail [dict get $ctx exe]]"
  if {[dict exists $ctx source]} { lappend parts [dict get $ctx source] }
  $W($w,info) configure -text [join $parts {  ·  }]
  set cb $W($w,corner)
  set vals [opa::corners $id]
  $cb configure -values $vals
  $cb set [dict get $ctx corner]
  $cb configure -state [expr {[opa::state $id] eq {ready} && [llength $vals] > 1 ? {readonly} : {disabled}}]
}

proc opaw::refresh_inputs {w} {
  variable W
  if {![info exists W($w,id)]} { return }
  set id $W($w,id)
  set in [opa::inputs $id]
  set ready [expr {[opa::state $id] eq {ready}}]
  foreach name $W($w,fields) {
    ## A field the user is typing into keeps its text, as long as it is still a
    ## field that can be typed into.
    if {$ready && [opaw::settable $w $name] && [focus] eq $W($w,entry,$name) && [opaw::typed $w $name]} { continue }
    opaw::put $w $name
  }
  ## which inputs can be the knob follows what is given
  opaw::refresh_design $w
  foreach c $W($w,envctl) { $c configure -state [expr {$ready ? {normal} : {disabled}}] }
  ## the corner box as well, where there is more than one corner to choose
  set cb $W($w,corner)
  $cb configure -state [expr {$ready && [llength [$cb cget -values]] > 1 ? {readonly} : {disabled}}]
  set W($w,drive) [dict get $in drive]
  set W($w,diode) [dict get $in diode]
  ## the figures under the device's properties
  set ctx [opa::ctx $id]
  set wv {}; set lv {}; set nfv 1
  foreach kn [dict get $ctx knobs] {
    set n [lindex $kn 0]
    switch -- [string tolower $n] {
      w { set wv [dict get $in $n] }
      l { set lv [dict get $in $n] }
      nf - ng { set nfv [dict get $in $n] }
    }
  }
  set wt [opa::total_width $id $in]
  set txt [dict create wl {} wf {} wt {}]
  if {$wt ne {} && $lv ne {} && $lv > 0} {
    set m 1
    foreach kn [dict get $ctx knobs] { if {[lindex $kn 0] in {mult m}} { set m [dict get $in [lindex $kn 0]] } }
    set w1 [expr {$wt / double($m)}]
    dict set txt wl [opa::plain [expr {$w1 / $lv}]]
    dict set txt wf [format %.6g [expr {$w1 / double($nfv)}]]
    dict set txt wt [format %.6g $wt]
  }
  foreach k {wl wf wt} { $W($w,derived,$k) configure -text [dict get $txt $k] }
  opaw::refresh_picture $w
}

## The rows of the right column: rebuilt when their order changed, else only the
## three value cells are written.
proc opaw::refresh_rows {w} {
  variable W
  if {![info exists W($w,id)]} { return }
  set id $W($w,id)
  set tv $W($w,tv)
  set rows [opa::rows $id]
  if {$rows ne $W($w,roworder)} {
    set sel [lindex [$tv selection] 0]
    $tv delete [$tv children {}]
    set last {}
    foreach r $rows {
      lassign $r name sec
      if {$sec ne $last && $sec ne {top}} {
        $tv insert {} end -id head$sec -tags head \
            -text [dict get {calc {-- computed --} rest {-- everything else --}} $sec]
      }
      set last $sec
      $tv insert {} end -id $name -text [opa::label $name]
    }
    set W($w,roworder) $rows
    if {$sel ne {} && [$tv exists $sel]} { $tv selection set $sel }
  }
  ## The target of the Design row stands out, and reads in the warning colour
  ## while it is not met.
  set d [opa::design $id]
  set tgt [expr {[dict get $d on] ? [dict get $d target] : {}}]
  set tags [expr {[lindex [opaw::design_verdict $id] 1] ? {target miss} : {target}}]
  foreach r $rows {
    set name [lindex $r 0]
    $tv item $name -values [list [opa::cell $id $name now] [opa::cell $id $name ref] [opa::cell $id $name change] \
                                 [opa::row_note $id $name]] \
        -tags [expr {$name eq $tgt ? $tags : {}}]
  }
  ## (the words of the matched pair's row stay whole: when the text size changes,
  ## and when they say why there is no figure)
  opaw::fit_note $w
  opaw::refresh_picture $w
}

## How wide the column of a row's words is: the words that stand beside the
## figure of the matched pair, or the ones that stand there now when they are
## longer, in the table's font.
proc opaw::note_width {{words {}}} {
  set a [font measure OpaMono $::opa::mm_words]
  set b [font measure OpaMono $words]
  return [expr {($a > $b ? $a : $b) + 16}]
}

## The column of a row's words takes what the table has beyond the names' own
## width and the three columns of figures, up to the width of its words: in a
## window dragged narrow it gives way before the names of the rows do. (The
## names' column takes the rest, as it did without this column.) Called with
## the table's new width when the window changes it, and with none when the
## words may have changed. Only a table clearly narrower than it asks to be
## counts as short (a few pixels of border are no shortage: a window at its own
## size must never be taken for a narrow one, or it would shrink at every
## turn); and words that change in a table that was not short get their whole
## width, so that a window at its own size grows with them as it did.
## The names' column is never narrower than its heading and the longest name of
## a row need at the text size in use (a name in the bold face of the target's
## row, with the cell's own space before it): words that come longer into a
## window that cannot grow are cut at the table's right edge, never the names.
## (A section line is no row's name: it has the room that is there. And the
## figures come before the names, as they did: in a table too narrow for the
## three columns of figures and the names, the names have what is left.)
proc opaw::fit_note {w {width {}}} {
  variable W
  if {![info exists W($w,tv)] || ![winfo exists $W($w,tv)]} { return }
  set tv $W($w,tv)
  set words {}
  if {[info exists W($w,id)]} { catch {set words [opa::row_note $W($w,id) dvgs_sigma]} }
  set nw [opaw::note_width $words]
  set need [expr {[font measure OpaBold [$tv heading #0 -text]] + 8}]
  foreach it [$tv children {}] {
    if {[lsearch -exact [$tv item $it -tags] head] >= 0} { continue }
    set n [expr {[font measure OpaBold [$tv item $it -text]] + 24}]
    if {$n > $need} { set need $n }
  }
  set turn [expr {$width eq {}}]
  if {$turn} { set width [winfo width $tv] }
  set short 0
  set room 0
  if {[winfo ismapped $tv] && $width > 1} {
    ## (the names' own width, and the table's border on both sides)
    set room [expr {$width - $need - 4}]
    foreach c {now ref change} { set room [expr {$room - [$tv column $c -width]}] }
    if {$room < $nw - 8} { set short 1 }
  }
  ## (a table too narrow for its figures: the names have the rest, as they had)
  set least [expr {$room >= 0 ? $need : ($need + $room > 20 ? $need + $room : 20)}]
  if {[$tv column #0 -minwidth] != $least} { $tv column #0 -minwidth $least }
  if {[$tv column #0 -width] < $least} { $tv column #0 -width $least }
  if {$turn && ![info exists W($w,note_short)]} { set short 0 }
  if {$short} {
    set nw [expr {$room < 0 ? 0 : $room}]
    set W($w,note_short) 1
  } elseif {!$turn} {
    unset -nocomplain W($w,note_short)
  }
  if {[$tv column note -width] != $nw} { $tv column note -width $nw }
}

## The tip of the operating point. While the row of the matched pair has no
## figure, the tip says why not, in a whole sentence: the row has room for a
## few words only. Where the process terms are drawn that reason and the
## sentence about the device's own rows are one paragraph (opa::mm_tip), and
## nothing is said of how a figure that is not there is worked out: the tip
## is then no taller than in a corner that draws the mismatch alone.
proc opaw::rows_tip {w} {
  variable W
  set t "The operating point: now, the ref column, and the change from ref.\nRight-click a row to make it the target of the Design row."
  append t "\n[opa::label dvgs_sigma]: the standard deviation of the difference of the gate voltages of two transistors of this size, each at this drain current, from the model's mismatch terms."
  if {[info exists W($w,id)] && ![catch {opa::mm_tip $W($w,id)} one] && $one ne {}} {
    append t "\n$one."
    return $t
  }
  ## Which two: with the gate tied to the drain the figure is another one.
  set tied 0
  if {[info exists W($w,id)]} { catch {set tied [dict get [opa::inputs $W($w,id)] diode]} }
  if {$tied} {
    append t "\nGate tied to drain: it is for two diode-connected transistors, each with its own gate on its own drain."
  } else {
    append t "\nBoth drains are held at this drain voltage; with `gate tied to drain` ticked it is for two diode-connected transistors."
  }
  if {[info exists W($w,id)]} {
    set why [lindex [opa::mm_note $W($w,id)] 1]
    if {$why ne {}} { append t "\nNo figure there now: $why." }
    ## the device's own rows, in a corner that draws the model's mismatch or
    ## its process terms
    set drawn [lindex [opa::mm_note $W($w,id)] 2]
    if {$drawn ne {}} { append t "\n$drawn." }
  }
  return $t
}

## ------------------------------------------------------------- the Design row

## A box that switches design mode on, the target (a row of the operating point)
## with the value wanted there, the knob (the input the tool may change to get
## it), and a few words on how the last search went.
proc opaw::build_design {w} {
  variable W
  set panel [opaw::color panel]
  set dz [labelframe $w.dz -text Design -font OpaBold -background $panel -padx 6 -pady 4]
  set W($w,dz) $dz
  set W($w,dzon) 0
  checkbutton $dz.on -text Target -font OpaFont -background $panel \
      -variable ::opaw::W($w,dzon) -command [list opaw::do $w design]
  ## The operating point's tip is tall where the row of the matched pair is
  ## explained: it must not lie over this row, where the answer of `Set ... as
  ## target` is read right after the menu, with the pointer still on the table.
  if {[info exists W($w,tv)]} { opaw::tip_under $W($w,tv) $dz.on }
  ttk::combobox $dz.target -width 9 -state readonly -font OpaFont
  bind $dz.target <<ComboboxSelected>> [list opaw::do $w target]
  label $dz.eq -text = -font OpaFont -background $panel
  opaw::field $w $dz.value @target
  label $dz.lk -text Knob -font OpaFont -background $panel
  ttk::combobox $dz.knob -width 5 -state readonly -font OpaFont
  bind $dz.knob <<ComboboxSelected>> [list opaw::do $w knob]
  ## Stop while a search is under way; Search after the user stopped one
  ## (opaw::refresh_design writes the word and whether it can be pressed).
  button $dz.stop -text Stop -width 6 -font OpaFont -state disabled \
      -command [list opaw::do $w stop]
  label $dz.res -text {} -font OpaFont -background $panel -anchor w
  set col 0
  foreach wdg [list $dz.on $dz.target $dz.eq $dz.value $dz.lk $dz.knob $dz.stop $dz.res] {
    grid $wdg -row 0 -column $col -sticky w -padx 3
    incr col
  }
  grid columnconfigure $dz 7 -weight 1
  opaw::tip $dz.on "Design mode: the tool changes the knob until the target row has the value beside it."
  opaw::tip $dz.target "The row of the operating point to bring to a value."
  opaw::tip $dz.value {} [list opaw::field_tip $w @target]
  opaw::tip $dz.knob "The input the tool may change to meet the target.\nW*L changes the width and the length together, at the W/L they have: the area."
  opaw::tip $dz.stop {} [list opaw::stop_tip $w]
  ## (the button is drawn again when the pointer comes onto it: the moment in
  ## which Search cannot be pressed ends on a timer, and a timer can be late)
  bind $dz.stop <Enter> "+[list opaw::refresh_design $w]"
  ## What the row names while design mode is off; kept from device to device.
  foreach k {dz_target dz_knob} { if {![info exists W($w,$k)]} { set W($w,$k) {} } }
  set W($w,dz_tnames) {}
  set W($w,dz_knames) {}
  return $dz
}

## What the Design row says about the last search: {text miss}; miss when the
## target is not met.
proc opaw::design_verdict {id} {
  set d [opa::design $id]
  if {![dict get $d on]} { return [list {} 0] }
  set kind [opa::output_kind [dict get $d target]]
  set got [opa::target_text $kind [dict get $d reached]]
  switch -- [dict get $d how] {
    seeking { return [list "searching ..." 0] }
    met     { return [list met 0] }
    grid {
      ## The knob's next value is past the target. A difference that shows in
      ## the figures written is said; one of more than a hundredth is a miss.
      if {$got eq [opa::target_text $kind [dict get $d value]]} { return [list met 0] }
      set off [expr {abs([dict get $d reached] - [dict get $d value])}]
      set lim [expr {0.01 * abs([dict get $d value]) + ($kind eq {volt} ? 1e-3 : 0)}]
      return [list "reached $got" [expr {$off > $lim}]]
    }
    near - budget { return [list "not met: the nearest is $got" 1] }
    flat    { return [list "not met: the knob does not move it" 1] }
    none    { return [list "no operating point" 1] }
    stopped { return [list "the search stopped" 1] }
    halt {
      ## The user stopped it (the Stop button). The value is said while it is
      ## the one the rows show: not after an input changed, and not while
      ## another target waits to be switched on. As near as a search that ends
      ## on the knob's grid counts as met, it is no miss.
      if {$got eq {} || [llength [opa::design_pending $id]]} { return [list "stopped" 1] }
      set off [expr {abs([dict get $d reached] - [dict get $d value])}]
      set lim [expr {0.01 * abs([dict get $d value]) + ($kind eq {volt} ? 1e-3 : 0)}]
      return [list "stopped: the nearest is $got" [expr {$off > $lim}]]
    }
  }
  return [list {} 0]
}

## What the Design row's button is right now: {word state}. `Stop` while a
## search is under way or about to begin (also while the models load again in
## the middle of one); `Search` after the user stopped one, to look for the
## target again; else `Stop`, which cannot be pressed. `Search` cannot be
## pressed while the models load, while another target waits to be switched on
## (that one is searched for by itself), and, when the window is named, for a
## moment after the press that stopped the search.
proc opaw::stop_button {id {w {}}} {
  variable W
  variable stop_guard_ms
  if {[opa::design_busy $id]} { return [list Stop normal] }
  set d [opa::design $id]
  if {![dict get $d on] || [dict get $d how] ne {halt}} { return [list Stop disabled] }
  if {[opa::state $id] ne {ready} || [llength [opa::design_pending $id]]} { return [list Stop disabled] }
  if {$w ne {} && [info exists W($w,stop_ms)]} {
    ## (a clock that was set back in between must not keep the button shut)
    set since [expr {[clock milliseconds] - $W($w,stop_ms)}]
    if {$since >= 0 && $since < $stop_guard_ms} { return [list Search disabled] }
  }
  return [list Search normal]
}

proc opaw::stop_tip {w} {
  variable W
  if {![info exists W($w,id)]} { return {} }
  lassign [opaw::stop_button $W($w,id) $w] word state
  if {$word eq {Search}} {
    return "Search again for the target, from where the knob stands now.\nUntil then nothing is searched for: the knob stays, whatever you change."
  }
  if {$state eq {normal}} {
    return "Stop the search that is under way.\nThe knob takes the nearest value found so far, and stays there until you press Search or change the target."
  }
  return "Stop: ends a search for the knob while one is under way.\nNothing is being searched for right now."
}

proc opaw::refresh_design {w} {
  variable W
  if {![info exists W($w,id)] || ![info exists W($w,dz)] || ![winfo exists $W($w,dz)]} { return }
  set id $W($w,id)
  set dz $W($w,dz)
  set d [opa::design $id]
  set on [dict get $d on]
  set ready [expr {[opa::state $id] eq {ready}}]
  set tnames {}
  set tlabels {}
  foreach r [opa::rows $id] {
    lappend tnames [lindex $r 0]
    lappend tlabels [opa::label [lindex $r 0]]
  }
  set knames [opa::design_knobs $id]
  set klabels {}
  foreach k $knames { lappend klabels [opa::input_label $id $k] }
  set W($w,dz_tnames) $tnames
  set W($w,dz_knames) $knames
  ## What the row names: what was asked for last while that waits for a solve
  ## to end, else the engine's target and knob while design mode is on, else
  ## what was named last, else a start (vdsat by W).
  set pend [opa::design_pending $id]
  if {[llength $pend]} {
    lassign $pend W($w,dz_target) W($w,dz_knob)
  } elseif {$on} {
    set W($w,dz_target) [dict get $d target]
    set W($w,dz_knob) [opa::design_knob $id]
  }
  if {$W($w,dz_target) ni $tnames} {
    set W($w,dz_target) [lindex $tnames 0]
    foreach n {vdsat vdss} { if {$n in $tnames} { set W($w,dz_target) $n; break } }
  }
  if {$W($w,dz_knob) ni $knames} {
    ## VGS and ID stand in for each other: the one that is given can be the knob.
    if {$W($w,dz_knob) in {vgs id}} {
      set W($w,dz_knob) [expr {{vgs} in $knames ? {vgs} : {id}}]
    } else {
      set W($w,dz_knob) [lindex $knames 0]
    }
  }
  ## (the lists are written only when they changed: this runs with every solve)
  if {[$dz.target cget -values] ne $tlabels} { $dz.target configure -values $tlabels }
  if {[$dz.target get] ne [opa::label $W($w,dz_target)]} { $dz.target set [opa::label $W($w,dz_target)] }
  if {[$dz.knob cget -values] ne $klabels} { $dz.knob configure -values $klabels }
  if {[$dz.knob get] ne [opa::input_label $id $W($w,dz_knob)]} { $dz.knob set [opa::input_label $id $W($w,dz_knob)] }
  ## (the box stays ticked while the switch-on waits)
  set W($w,dzon) [expr {$on || [llength $pend] > 0}]
  ## A row that has just become the target is brought into view, once.
  set tgt [expr {$on ? $W($w,dz_target) : {}}]
  if {![info exists W($w,dz_seen)] || $W($w,dz_seen) ne $tgt} {
    set W($w,dz_seen) $tgt
    if {$tgt ne {}} { catch {$W($w,tv) see $tgt} }
  }
  $dz.on configure -state [expr {$ready ? {normal} : {disabled}}]
  $dz.target configure -state [expr {$ready ? {readonly} : {disabled}}]
  $dz.knob configure -state [expr {$ready ? {readonly} : {disabled}}]
  ## the value, unless the user is typing one
  if {!($ready && $on && [focus] eq $W($w,entry,@target) && [opaw::typed $w @target])} {
    opaw::put $w @target
  }
  lassign [opaw::design_verdict $id] text miss
  $dz.res configure -text $text -foreground [opaw::color [expr {$miss ? {accent} : {muted}}]]
  lassign [opaw::stop_button $id $w] word state
  if {[$dz.stop cget -text] ne $word} { $dz.stop configure -text $word }
  if {[$dz.stop cget -state] ne $state} { $dz.stop configure -state $state }
}

## Right-click on a row of the operating point: make it the target. That switches
## design mode on, with the knob the Design row names.
proc opaw::set_as_target {w name} {
  variable W
  if {![info exists W($w,id)]} { return }
  set W($w,dz_target) $name
  set W($w,dzon) 1
  opaw::do $w design
}

## Make an input the knob (the list of the Design row, or right-click on a
## field). While design mode is off this only fills the Design row. While it is
## on, the target keeps its value and the knob before keeps what was found for
## it; a target that still waits for a solve to end takes the new knob with it.
proc opaw::use_as_knob {w name} {
  variable W
  if {![info exists W($w,id)]} { return }
  set id $W($w,id)
  if {$name ni [opa::design_knobs $id]} {
    opaw::status_text $w "[opaw::field_label $w $name] cannot be the knob right now: the knob is a size, a count, the one of VGS and ID that is given, or VDS"
    opaw::refresh_design $w
    return
  }
  set W($w,dz_knob) $name
  set d [opa::design $id]
  set pend [opa::design_pending $id]
  if {[llength $pend]} {
    opa::design_drop_pending $id
    if {[catch {opa::design_on $id [lindex $pend 0] $name} e]} { opaw::status_text $w $e }
  } elseif {[dict get $d on] && [opa::design_knob $id] ne $name} {
    ## (the knob that is the knob already asks for nothing: the list sends its
    ## event also for the item that was chosen before, and a search the user
    ## stopped must not start over that)
    if {[catch {opa::design_on $id [dict get $d target] $name [dict get $d value]} e]} { opaw::status_text $w $e }
  }
  opaw::refresh_design $w
}

## The menus of a right-click: made here, shown by opaw::row_menu and
## opaw::field_menu.
proc opaw::row_menu_make {w name} {
  variable W
  set m $w.popup
  catch {destroy $m}
  menu $m -tearoff 0
  $m add command -label "Set [opa::label $name] as target" -command [list opaw::set_as_target $w $name]
  if {[dict get [opa::design $W($w,id)] on] || [llength [opa::design_pending $W($w,id)]]} {
    $m add command -label "Design off" -command [list apply {{w} { set ::opaw::W($w,dzon) 0; opaw::do $w design }} $w]
  }
  return $m
}

proc opaw::field_menu_make {w name} {
  variable W
  set m $w.popup
  catch {destroy $m}
  menu $m -tearoff 0
  $m add command -label "Use [opaw::field_label $w $name] as knob" -command [list opaw::use_as_knob $w $name] \
      -state [expr {$name in [opa::design_knobs $W($w,id)] ? {normal} : {disabled}}]
  return $m
}

proc opaw::row_menu {w x y X Y} {
  variable W
  if {![info exists W($w,id)]} { return }
  set tv $W($w,tv)
  set name [$tv identify row $x $y]
  if {$name eq {} || [string match head* $name]} { return }
  $tv selection set $name
  set m [opaw::row_menu_make $w $name]
  tk_popup $m $X $Y
  opaw::tip_menu $m
}

proc opaw::field_menu {w name X Y} {
  variable W
  if {![info exists W($w,id)]} { return }
  set m [opaw::field_menu_make $w $name]
  tk_popup $m $X $Y
  opaw::tip_menu $m
}

## ------------------------------------------------------------------ the picture

## A plain MOS symbol; the PMOS has its source on top. Text items carry the
## terminal voltages (relative to the source) and the drain current.
proc opaw::draw_device {w} {
  variable W
  set c $W($w,pic)
  set ctx [opa::ctx $W($w,id)]
  set p [expr {[dict get $ctx sgn] < 0}]
  $c delete all
  set ink [opaw::color fieldfg]
  ## gate lead and plate, channel, the two leads on the right, body lead
  $c create line 30 100 78 100 -fill $ink -width 2
  $c create line 78 68 78 132 -fill $ink -width 2
  $c create line 88 60 88 140 -fill $ink -width 2
  $c create line 88 72 128 72 128 30 -fill $ink -width 2
  $c create line 88 128 128 128 128 170 -fill $ink -width 2
  $c create line 88 100 160 100 -fill $ink -width 2
  if {$p} {
    $c create oval 70 96 78 104 -outline $ink -width 2 -fill [opaw::color table]
    $c create line 110 100 98 94 98 106 110 100 -fill $ink -width 2
  } else {
    $c create line 90 100 102 94 102 106 90 100 -fill $ink -width 2
  }
  set top [expr {$p ? {S} : {D}}]
  set bot [expr {$p ? {D} : {S}}]
  $c create text 134 26 -anchor w -font OpaMono -fill $ink -tags t$top
  $c create text 134 176 -anchor w -font OpaMono -fill $ink -tags t$bot
  $c create text 6 86 -anchor w -font OpaMono -fill $ink -tags tG
  $c create text 150 88 -anchor w -font OpaMono -fill $ink -tags tB
  $c create text 134 [expr {$p ? 150 : 50}] -anchor w -font OpaMono -fill [opaw::color accent] -tags tI
}

proc opaw::refresh_picture {w} {
  variable W
  if {![info exists W($w,pic)] || ![winfo exists $W($w,pic)]} { return }
  set c $W($w,pic)
  set id $W($w,id)
  set in [opa::inputs $id]
  set out [opa::outputs $id]
  $c itemconfigure tS -text "S 0"
  $c itemconfigure tG -text "G [opaw::field_text volt [dict get $in vgs]]"
  $c itemconfigure tD -text "D [opaw::field_text volt [dict get $in vds]]"
  $c itemconfigure tB -text "B [opaw::field_text volt [dict get $in vbs]]"
  set i {}
  if {[dict exists $out id]} { set i "id [opa::eng [dict get $out id]]" }
  $c itemconfigure tI -text $i
}
