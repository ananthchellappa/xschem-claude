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

namespace eval opaw {
  variable W
  array set W {}
  variable top .opa
  variable fontsize 0
}

proc opaw::have_tk {} {
  return [expr {[info commands ::toplevel] ne {} && [info commands ::winfo] ne {}}]
}

proc opaw::say {msg} {
  if {[catch {xschem::notify $msg}]} { catch {puts $msg} }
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
  set what none
  set name {}
  catch {lassign [rdw::_selected_instance] what name}
  if {$what ne {one}} {
    opaw::say "OP Analyzer: select one transistor on the schematic first, then press 7 (or Tools > OP Analyzer)."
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
    opaw::say "OP Analyzer: $ctx"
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
  foreach n [dict get $ctx notes] { opaw::say "OP Analyzer: $n" }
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
    len   { return [format %.6g $v] }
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
  if {[winfo exists $w]} {
    foreach c [winfo children $w] { destroy $c }
  } else {
    toplevel $w -background $panel
    wm protocol $w WM_DELETE_WINDOW [list opaw::close $w]
    bind $w <Destroy> [list opaw::_destroyed $w %W]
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
  pack $tb.aa $tb.up $tb.down $tb.add $tb.del -side left -padx 2 -pady 3
  pack $tb.reset $tb.mark -side right -padx 2 -pady 3
  label $w.info -background $panel -foreground [opaw::color muted] -font OpaFont -anchor w
  set W($w,info) $w.info

  ## body: device | picture | operating point
  set body [frame $w.body -background $panel]
  set dev [labelframe $body.dev -text Device -font OpaBold -background $panel -padx 6 -pady 4]
  set r 0
  foreach kn [dict get $ctx knobs] {
    lassign $kn name kind
    label $dev.l$r -text $name -font OpaFont -background $panel -anchor w
    opaw::field $w $dev.e$r $name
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

  set op [frame $body.op -background $panel]
  ttk::treeview $op.tv -columns {now ref change} -show {tree headings} -style Opa.Treeview \
      -selectmode browse -height 16 -yscrollcommand [list $op.sb set]
  $op.tv heading #0 -text {Operating point} -anchor w
  $op.tv heading now -text now -anchor e
  $op.tv heading ref -text ref -anchor e
  $op.tv heading change -text change -anchor e
  $op.tv column #0 -width 130 -stretch 1
  foreach c {now ref change} { $op.tv column $c -width 78 -anchor e -stretch 0 }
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

  set dz [opaw::build_design $w]

  pack $tb -side top -fill x -padx 4
  pack $w.info -side top -fill x -padx 8
  pack $w.status -side bottom -fill x -padx 8 -pady {0 4}
  pack $dz -side bottom -fill x -padx 6 -pady {0 3}
  pack $env -side bottom -fill x -padx 6 -pady 3
  pack $body -side top -fill both -expand 1

  opaw::refresh_all $w
  catch {raise_toplevel $w}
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
## the engine's value.
proc opaw::commit {w name} {
  variable W
  if {![info exists W($w,id)] || ![opaw::typed $w $name]} { return }
  set id $W($w,id)
  set text [$W($w,entry,$name) get]
  if {[catch {opa::parse $text} v]} {
    opaw::status_text $w "[opaw::field_label $w $name]: $v"
  } elseif {$name eq {@target}} {
    if {[catch {opa::set_target $id $v} note]} { opaw::status_text $w "target: $note" }
  } elseif {[catch {opa::set_input $id $name $v} note]} {
    opaw::status_text $w "[opaw::field_label $w $name]: $note"
  }
  opaw::put $w $name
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

## The toolbar and the environment controls.
proc opaw::do {w what} {
  variable W
  if {![info exists W($w,id)]} { return }
  set id $W($w,id)
  switch -- $what {
    mark   { opa::mark $id; opaw::status_text $w "the reference column now holds these values" }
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
  if {[dict get $ctx corner] ne {}} { lappend parts [dict get $ctx corner] }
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
    $tv item $name -values [list [opa::cell $id $name now] [opa::cell $id $name ref] [opa::cell $id $name change]] \
        -tags [expr {$name eq $tgt ? $tags : {}}]
  }
  opaw::refresh_picture $w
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
  ttk::combobox $dz.target -width 9 -state readonly -font OpaFont
  bind $dz.target <<ComboboxSelected>> [list opaw::do $w target]
  label $dz.eq -text = -font OpaFont -background $panel
  opaw::field $w $dz.value @target
  label $dz.lk -text Knob -font OpaFont -background $panel
  ttk::combobox $dz.knob -width 5 -state readonly -font OpaFont
  bind $dz.knob <<ComboboxSelected>> [list opaw::do $w knob]
  label $dz.res -text {} -font OpaFont -background $panel -anchor w
  set col 0
  foreach wdg [list $dz.on $dz.target $dz.eq $dz.value $dz.lk $dz.knob $dz.res] {
    grid $wdg -row 0 -column $col -sticky w -padx 3
    incr col
  }
  grid columnconfigure $dz 6 -weight 1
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
  }
  return [list {} 0]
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
    set W($w,dz_knob) [dict get $d knob]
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
  } elseif {[dict get $d on]} {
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
  tk_popup [opaw::row_menu_make $w $name] $X $Y
}

proc opaw::field_menu {w name X Y} {
  variable W
  if {![info exists W($w,id)]} { return }
  tk_popup [opaw::field_menu_make $w $name] $X $Y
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
