# tests/headless/probes_to_saves_fixture.tcl -- a small PDK workarea for the suites of
# tools/migrate/probes_to_saves.py (issue 1901). Sourced, never run.
#
#   p2s_fixture <folder> <repo>   builds <folder>/wa: a cadence_style_rc, a library
#                                 registry and the library `tlib`, and answers <folder>/wa
#
# Every device is a primitive of the `devices` library, so no model file is needed and a
# stock ngspice can run the benches.
#
# THE CELLS, and what each is there for
#   amp   a block with the ports IN, OUT, VSS. Ammeter VIN stands between the port IN and
#         R1; ammeter VO between R2 and the port OUT; a spice_probe sits on the net MID.
#         It has a state of its own: as a design, its ports lead nowhere.
#   tb    the bench of amp (instance x1), with one of each case:
#           VM1  in series with the source V1                 -> the source's own current
#           VB   at a branch, two pins on each side           -> a sum, named after it
#           VK   read by the current-controlled source F1     -> stays
#           VJ   between the labels A1 and A2                 -> the nets are joined, A2 renamed
#           VN   savecurrent=false                            -> goes, no row
#           pv   a spice_probe on OUTN, which the state holds as the bare row OUTN
#           pd   a spice_probe_vdiff on VDD and OUTN
#         Its state names VM1 in a row, in an expression and in a viewer trace, names VJ
#         and VB only inside expressions that name their analysis (one with the Cadence
#         quotes and blanks), and holds a row for the net A2.
#   tb2   a bench with an ammeter and NO state: one is made.
#   gal   a gallery: it shows tb2 through a symbol with no pins, and has a state. Nothing
#         of tb2's may reach that state.
#   old   a sheet that simulates through a .control block drawn on it: not touched.

proc p2s_fx_write {path text} {
  file mkdir [file dirname $path]
  set fd [open $path w]
  fconfigure $fd -translation binary
  puts -nonewline $fd $text
  close $fd
}

set ::P2S_FX_HEAD "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\nS {}\nF {}\nE {}\n"

proc p2s_fx_amp_sch {} {
  return "${::P2S_FX_HEAD}C {devices/ipin} 0 -100 0 0 {name=p1 lab=IN}
C {devices/ammeter} 0 -70 0 0 {name=VIN}
C {devices/res} 0 -10 0 0 {name=R1 value=1k m=1}
C {devices/lab_pin} 0 20 0 0 {name=l1 lab=MID}
C {devices/spice_probe} 0 20 0 0 {name=p1 attrs=\"\"}
C {devices/lab_pin} 100 -40 0 0 {name=l2 lab=MID}
C {devices/res} 100 -10 0 0 {name=R2 value=2k m=1}
C {devices/ammeter} 100 50 0 0 {name=VO}
C {devices/opin} 100 80 0 0 {name=p2 lab=OUT}
C {devices/lab_pin} 200 -40 0 0 {name=l3 lab=MID}
C {devices/capa} 200 -10 0 0 {name=C1 value=1p m=1}
C {devices/iopin} 200 20 0 0 {name=p3 lab=VSS}
"
}

proc p2s_fx_amp_sym {} {
  return "v {xschem version=3.4.8RC file_version=1.3}
G {}
K {type=subcircuit
format=\"@name @pinlist @symname\"
template=\"name=x1\"
}
V {}
S {}
F {}
E {}
L 4 -40 -20 40 -20 {}
L 4 -40 20 40 20 {}
L 4 -40 -20 -40 20 {}
L 4 40 -20 40 20 {}
B 5 -62.5 -2.5 -57.5 2.5 {name=IN dir=in}
B 5 57.5 -2.5 62.5 2.5 {name=OUT dir=out}
B 5 -2.5 37.5 2.5 42.5 {name=VSS dir=inout}
T {@symname} -30 -6 0 0 0.3 0.3 {}
T {@name} 45 -32 0 0 0.2 0.2 {}
"
}

proc p2s_fx_tb_sch {} {
  return "${::P2S_FX_HEAD}N 500 -40 600 -40 {lab=#net2}
C {devices/lab_pin} 0 -100 0 0 {name=l1 lab=VDD}
C {devices/ammeter} 0 -70 0 0 {name=VM1}
C {devices/vsource} 0 -10 0 0 {name=V1 value=1.2}
C {devices/gnd} 0 20 0 0 {name=g1 lab=GND}
C {tlib/amp} 300 -100 0 0 {name=x1}
C {devices/lab_pin} 240 -100 0 0 {name=l2 lab=VDD}
C {devices/lab_pin} 360 -100 0 1 {name=l3 lab=OUTN}
C {devices/gnd} 300 -60 0 0 {name=g2 lab=GND}
C {devices/lab_pin} 500 -100 0 0 {name=l4 lab=OUTN}
C {devices/ammeter} 500 -70 0 0 {name=VB}
C {devices/res} 500 -10 0 0 {name=RA value=10k m=1}
C {devices/gnd} 500 20 0 0 {name=g3 lab=GND}
C {devices/res} 600 -10 0 0 {name=RB value=20k m=1}
C {devices/gnd} 600 20 0 0 {name=g4 lab=GND}
C {devices/lab_pin} 700 -100 0 0 {name=l5 lab=OUTN}
C {devices/capa} 700 -70 0 0 {name=CL value=1p m=1}
C {devices/gnd} 700 -40 0 0 {name=g5 lab=GND}
C {devices/lab_pin} 900 -100 0 0 {name=l6 lab=VDD}
C {devices/ammeter} 900 -70 0 0 {name=VK}
C {devices/res} 900 -10 0 0 {name=RK value=5k m=1}
C {devices/gnd} 900 20 0 0 {name=g6 lab=GND}
C {devices/lab_pin} 1000 -40 0 0 {name=l7 lab=FX}
C {devices/cccs} 1000 -10 0 0 {name=F1 vnam=VK value=2}
C {devices/gnd} 1000 20 0 0 {name=g7 lab=GND}
C {devices/lab_pin} 1100 -40 0 0 {name=l8 lab=FX}
C {devices/res} 1100 -10 0 0 {name=RF value=1k m=1}
C {devices/gnd} 1100 20 0 0 {name=g8 lab=GND}
C {devices/lab_pin} 1300 -100 0 0 {name=l9 lab=VDD}
C {devices/res} 1300 -70 0 0 {name=RJ1 value=3k m=1}
C {devices/lab_pin} 1300 -40 0 0 {name=l10 lab=A1}
C {devices/ammeter} 1300 -10 0 0 {name=VJ}
C {devices/lab_pin} 1300 20 0 0 {name=l11 lab=A2}
C {devices/res} 1300 50 0 0 {name=RJ2 value=4k m=1}
C {devices/gnd} 1300 80 0 0 {name=g9 lab=GND}
C {devices/spice_probe} 360 -100 0 0 {name=pv attrs=\"\"}
C {devices/lab_pin} 1500 -100 0 0 {name=l12 lab=VDD}
C {devices/spice_probe_vdiff} 1500 -80 0 0 {name=pd}
C {devices/lab_pin} 1500 -60 0 0 {name=l13 lab=OUTN}
C {devices/lab_pin} 1700 -100 0 0 {name=l14 lab=VDD}
C {devices/ammeter} 1700 -70 0 0 {name=VN savecurrent=false}
C {devices/res} 1700 -10 0 0 {name=RN value=7k m=1}
C {devices/gnd} 1700 20 0 0 {name=g10 lab=GND}
"
}

proc p2s_fx_tb_state {} {
  return "version 1
simulator ngspice
design {lib tlib cell tb view schematic}
rundir {}
temperature 27
models {}
variables {}
analyses {{type op enabled 1} {type dc enabled 0} {type ac enabled 0} {type tran enabled 0}}
outputs {{name Ivdd expr i(VM1) save 1 plot 1} {name gain expr v(outn)/i(vm1) save 0 plot 0} {name {} expr v(a2) plot 0 save 1} {name OUTN expr OUTN save 1 plot 1} {name g2 expr vdc(outn)/idc(vj) save 0 plot 0} {name g3 expr {vdc(outn) / idc( \"VB\" )} save 0 plot 0} {name tr expr -it(VM1) save 0 plot 0}}
save_all_v 0
save_all_i 0
options {}
includes {}
pre_commands {}
viewer {open 0 sharedx 0 rawfile {} graphs {{traces {{expr i(VM1) name Ivdd vec i(VM1) color 4 byase 1} {expr v(outn) name {} vec v(outn) color 5}} logx 0 logy 0}} mode multi target 0}
"
}

proc p2s_fx_plain_state {cell} {
  return "version 1
simulator ngspice
design {lib tlib cell $cell view schematic}
rundir {}
temperature 27
models {}
variables {}
analyses {{type op enabled 1} {type dc enabled 0} {type ac enabled 0} {type tran enabled 0}}
outputs {}
save_all_v 0
save_all_i 0
options {}
includes {}
pre_commands {}
viewer {}
"
}

proc p2s_fx_tb2_sch {} {
  return "${::P2S_FX_HEAD}C {devices/vsource} 0 -10 0 0 {name=V1 value=1}
C {devices/gnd} 0 20 0 0 {name=g1 lab=GND}
C {devices/ammeter} 0 -70 2 0 {name=VM}
C {devices/lab_pin} 0 -100 0 0 {name=l1 lab=TOPN}
C {devices/lab_pin} 100 -40 0 0 {name=l2 lab=TOPN}
C {devices/res} 100 -10 0 0 {name=R1 value=1k m=1}
C {devices/gnd} 100 20 0 0 {name=g2 lab=GND}
"
}

proc p2s_fx_icon_sym {} {
  return "v {xschem version=3.4.8RC file_version=1.3}
G {}
K {type=subcircuit
format=\"@name @pinlist @symname\"
template=\"name=x1\"
}
V {}
S {}
F {}
E {}
L 4 -40 -20 40 -20 {}
L 4 -40 20 40 20 {}
L 4 -40 -20 -40 20 {}
L 4 40 -20 40 20 {}
T {@symname} -30 -6 0 0 0.3 0.3 {}
"
}

proc p2s_fx_gal_sch {} {
  return "${::P2S_FX_HEAD}C {tlib/tb2} 0 0 0 0 {name=x1}
"
}

proc p2s_fx_old_sch {} {
  return "${::P2S_FX_HEAD}C {devices/vsource} 0 -10 0 0 {name=V1 value=1}
C {devices/gnd} 0 20 0 0 {name=g1 lab=GND}
C {devices/ammeter} 0 -70 0 0 {name=VM}
C {devices/res} 0 -130 0 0 {name=R1 value=1k m=1}
C {devices/gnd} 0 -160 0 0 {name=g2 lab=GND}
C {devices/code_shown} 200 -100 0 0 {name=NGSPICE only_toplevel=true value=\"
.control
op
print i(vm)
.endc
\"}
"
}

proc p2s_fixture {folder repo} {
  set wa [file join $folder wa]
  file delete -force $wa
  p2s_fx_write [file join $wa cadence_style_rc] \
"set _ws \[file dirname \[file normalize \[info script\]\]\]
source \[file join $repo src cadence_style_rc\]
set XSCHEM_LIBRARY_DEFS \[file join \$_ws xschem_libs library.defs\]
set library_registry_defs_only 1
set XSCHEM_LIBRARY_PATH {}
set library_default_layout nested
unset _ws
"
  p2s_fx_write [file join $wa xschem_libs library.defs] \
    "DEFINE devices [file join $repo xschem_libs_newsym devices]\nDEFINE tlib tlib\n"
  set lib [file join $wa xschem_libs tlib]
  p2s_fx_write [file join $lib amp schematic amp.sch] [p2s_fx_amp_sch]
  p2s_fx_write [file join $lib amp symbol amp.sym] [p2s_fx_amp_sym]
  p2s_fx_write [file join $lib amp ngspice_state1 amp.state] [p2s_fx_plain_state amp]
  p2s_fx_write [file join $lib tb schematic tb.sch] [p2s_fx_tb_sch]
  p2s_fx_write [file join $lib tb ngspice_state1 tb.state] [p2s_fx_tb_state]
  p2s_fx_write [file join $lib tb2 schematic tb2.sch] [p2s_fx_tb2_sch]
  p2s_fx_write [file join $lib tb2 symbol tb2.sym] [p2s_fx_icon_sym]
  p2s_fx_write [file join $lib gal schematic gal.sch] [p2s_fx_gal_sch]
  p2s_fx_write [file join $lib gal ngspice_state1 gal.state] [p2s_fx_plain_state gal]
  p2s_fx_write [file join $lib old schematic old.sch] [p2s_fx_old_sch]
  return $wa
}

# ============================================================================
#   p2s_fixture2 <folder> <repo>   builds <folder>/wb, a second workarea: the cases the
#                                  review of the utility found, one small bench each
#
#   k1    what stays: VPA and VPB in parallel (both stay), Imeas (its name is no V source),
#         VGL between a port and ground, VIC whose net B2 a text block names
#   k2    a sheet with CRLF line ends; VQ between the labels Q1 and "Q2" (quoted); rows
#         that name Q2 as one side of a difference, as a bare word and negated
#   k3    a sheet whose last record is a wire with no line end; probe pa at the end of a
#         wire stub (the stub goes), probe pb in the run of a wire (the wire stays)
#   blk2  a block: VIN between its port IN and R1
#   k4    two instances of blk2; the state names the first one's ammeter
#   blk3  as blk2
#   k5    one instance of blk3 and a text block that names its ammeter: VIN stays
#   k6    a state with CRLF line ends, a row with Save off, a postfix row, a measurement,
#         and a dc sweep of VSW (VSW stays)
#   k7    a label and a difference probe both called p1; the state holds two keys on one line
#   blk4  a block with a probe inside
#   k8    a bus of two instances of blk4: the probe's net cannot be named there, so it stays
#   k9    the sheet's own spice text (its S block) names the ammeter's current: it stays
#   k10   the sheet's own spice text names the net that would be renamed: the ammeter stays
#   k11   a graph on the sheet plots the net that would be renamed: the ammeter stays
#   (k3 also holds a probe pg on ground: it goes and leaves no row)

proc p2s_fx_blk_sym {} {
  return "v {xschem version=3.4.8RC file_version=1.3}
G {}
K {type=subcircuit
format=\"@name @pinlist @symname\"
template=\"name=x1\"
}
V {}
S {}
F {}
E {}
L 4 -40 -20 40 -20 {}
L 4 -40 20 40 20 {}
L 4 -40 -20 -40 20 {}
L 4 40 -20 40 20 {}
B 5 -62.5 -2.5 -57.5 2.5 {name=IN dir=in}
B 5 57.5 -2.5 62.5 2.5 {name=OUT dir=out}
T {@symname} -30 -6 0 0 0.3 0.3 {}
T {@name} 45 -32 0 0 0.2 0.2 {}
"
}
proc p2s_fx_blk_sch {} {
  return "${::P2S_FX_HEAD}C {devices/ipin} 0 -100 0 0 {name=p1 lab=IN}
C {devices/ammeter} 0 -70 0 0 {name=VIN}
C {devices/res} 0 -10 0 0 {name=R1 value=1k m=1}
C {devices/opin} 0 20 0 0 {name=p2 lab=OUT}
"
}
proc p2s_fx_state {cell outputs {more {}} {analyses {{type op enabled 1} {type dc enabled 0} {type ac enabled 0} {type tran enabled 0}}}} {
  return "version 1
simulator ngspice
design {lib tlib cell $cell view schematic}
rundir {}
temperature 27
models {}
variables {}
analyses [list $analyses]
outputs [list $outputs]
save_all_v 0
save_all_i 0
options {}
includes {}
pre_commands {}
viewer {}
$more"
}

proc p2s_fixture2 {folder repo} {
  set wa [file join $folder wb]
  file delete -force $wa
  p2s_fx_write [file join $wa cadence_style_rc] \
"set _ws \[file dirname \[file normalize \[info script\]\]\]
source \[file join $repo src cadence_style_rc\]
set XSCHEM_LIBRARY_DEFS \[file join \$_ws xschem_libs library.defs\]
set library_registry_defs_only 1
set XSCHEM_LIBRARY_PATH {}
set library_default_layout nested
unset _ws
"
  p2s_fx_write [file join $wa xschem_libs library.defs] \
    "DEFINE devices [file join $repo xschem_libs_newsym devices]\nDEFINE tlib tlib\n"
  set lib [file join $wa xschem_libs tlib]
  set H $::P2S_FX_HEAD

  # ---- k1: what stays
  p2s_fx_write [file join $lib k1 schematic k1.sch] "${H}C {devices/vsource} 0 -10 0 0 {name=V1 value=1}
C {devices/lab_pin} 0 -40 0 0 {name=l1 lab=N1}
C {devices/gnd} 0 20 0 0 {name=g1 lab=GND}
C {devices/lab_pin} 200 -100 0 0 {name=l2 lab=N1}
C {devices/ammeter} 200 -70 0 0 {name=VPA}
C {devices/lab_pin} 200 -40 0 0 {name=l3 lab=N2}
C {devices/lab_pin} 300 -100 0 0 {name=l4 lab=N1}
C {devices/ammeter} 300 -70 0 0 {name=VPB}
C {devices/lab_pin} 300 -40 0 0 {name=l5 lab=N2}
C {devices/lab_pin} 400 -40 0 0 {name=l6 lab=N2}
C {devices/res} 400 -10 0 0 {name=R1 value=1k m=1}
C {devices/gnd} 400 20 0 0 {name=g2 lab=GND}
C {devices/lab_pin} 600 -100 0 0 {name=l7 lab=N1}
C {devices/ammeter} 600 -70 0 0 {name=Imeas}
C {devices/res} 600 -10 0 0 {name=R2 value=1k m=1}
C {devices/gnd} 600 20 0 0 {name=g3 lab=GND}
C {devices/iopin} 800 -100 0 0 {name=p1 lab=PX}
C {devices/ammeter} 800 -70 0 0 {name=VGL}
C {devices/gnd} 800 -40 0 0 {name=g4 lab=GND}
C {devices/lab_pin} 1100 -100 0 0 {name=l8 lab=N1}
C {devices/res} 1100 -70 0 0 {name=R4 value=1k m=1}
C {devices/lab_pin} 1100 -40 0 0 {name=l9 lab=B1}
C {devices/lab_pin} 1000 -100 0 0 {name=l10 lab=B1}
C {devices/ammeter} 1000 -70 0 0 {name=VIC}
C {devices/lab_pin} 1000 -40 0 0 {name=l11 lab=B2}
C {devices/res} 1000 -10 0 0 {name=R3 value=1k m=1}
C {devices/gnd} 1000 20 0 0 {name=g5 lab=GND}
C {devices/code} 1300 -100 0 0 {name=START only_toplevel=false value=\".ic v(B2)=0.3\"}
"
  p2s_fx_write [file join $lib k1 ngspice_state1 k1.state] [p2s_fx_state k1 {}]

  # ---- k2: CRLF, a quoted label, the spellings of a renamed net
  p2s_fx_write [file join $lib k2 schematic k2.sch] [string map [list \n \r\n] "${H}N 100 -100 150 -100 {lab=Q1}
C {devices/vsource} 0 -10 0 0 {name=V1 value=1}
C {devices/gnd} 0 20 0 0 {name=g1 lab=GND}
C {devices/lab_pin} 0 -100 0 0 {name=l1 lab=Q1}
C {devices/ammeter} 0 -70 0 0 {name=VQ}
C {devices/lab_pin} 0 -40 0 0 {name=l2 lab=\"Q2\"}
C {devices/res} 100 -70 0 0 {name=R1 value=1k m=1}
C {devices/lab_pin} 150 -100 0 0 {name=l3 lab=Q1}
C {devices/gnd} 100 -40 0 0 {name=g2 lab=GND}
"]
  p2s_fx_write [file join $lib k2 ngspice_state1 k2.state] [p2s_fx_state k2 \
    {{name d expr v(q2,0) save 0 plot 0} {name w expr q2*2 save 0 plot 0} {name n expr -q2 save 0 plot 0} {name o expr v(xq2)+i(q2) save 0 plot 0}}]

  # ---- k3: no line end after the last record, a stub, a probe in a wire's run
  p2s_fx_write [file join $lib k3 schematic k3.sch] "${H}C {devices/vsource} 0 -10 0 0 {name=V1 value=1}
C {devices/lab_pin} 0 -40 0 0 {name=l1 lab=S1}
C {devices/gnd} 0 20 0 0 {name=g1 lab=GND}
C {devices/lab_pin} 100 -40 0 0 {name=l2 lab=S1}
C {devices/res} 100 -10 0 0 {name=R1 value=1k m=1}
C {devices/gnd} 100 20 0 0 {name=g2 lab=GND}
C {devices/spice_probe} 200 -40 0 0 {name=pa attrs=\"\"}
C {devices/res} 300 -10 0 0 {name=R3 value=1k m=1}
C {devices/gnd} 300 20 0 0 {name=g3 lab=GND}
C {devices/lab_pin} 400 -40 0 0 {name=l3 lab=S1}
C {devices/spice_probe} 350 -40 0 0 {name=pb attrs=\"\"}
C {devices/lab_pin} 500 -100 0 0 {name=l4 lab=S1}
C {devices/ammeter} 500 -70 0 0 {name=VS}
C {devices/res} 500 -10 0 0 {name=R4 value=1k m=1}
C {devices/gnd} 500 20 0 0 {name=g4 lab=GND}
C {devices/spice_probe} 100 20 0 0 {name=pg attrs=\"\"}
N 100 -40 200 -40 {lab=S1}
N 300 -40 400 -40 {lab=S1}"
  p2s_fx_write [file join $lib k3 ngspice_state1 k3.state] [p2s_fx_state k3 {}]

  # ---- blk2, blk3 and their benches
  foreach b {blk2 blk3} {
    p2s_fx_write [file join $lib $b schematic $b.sch] [p2s_fx_blk_sch]
    p2s_fx_write [file join $lib $b symbol $b.sym] [p2s_fx_blk_sym]
  }
  p2s_fx_write [file join $lib k4 schematic k4.sch] "${H}C {devices/vsource} 0 -10 0 0 {name=V1 value=1}
C {devices/lab_pin} 0 -40 0 0 {name=l1 lab=VA}
C {devices/gnd} 0 20 0 0 {name=g1 lab=GND}
C {tlib/blk2} 300 -100 0 0 {name=x1}
C {devices/lab_pin} 240 -100 0 0 {name=l2 lab=VA}
C {devices/gnd} 360 -100 0 0 {name=g2 lab=GND}
C {tlib/blk2} 300 100 0 0 {name=x2}
C {devices/lab_pin} 240 100 0 0 {name=l3 lab=VA}
C {devices/gnd} 360 100 0 0 {name=g3 lab=GND}
"
  p2s_fx_write [file join $lib k4 ngspice_state1 k4.state] [p2s_fx_state k4 {{name ix1 expr i(v.x1.vin) save 1 plot 0}}]
  p2s_fx_write [file join $lib k5 schematic k5.sch] "${H}C {devices/vsource} 0 -10 0 0 {name=V1 value=1}
C {devices/lab_pin} 0 -40 0 0 {name=l1 lab=VA}
C {devices/gnd} 0 20 0 0 {name=g1 lab=GND}
C {tlib/blk3} 300 -100 0 0 {name=x1}
C {devices/lab_pin} 240 -100 0 0 {name=l2 lab=VA}
C {devices/gnd} 360 -100 0 0 {name=g2 lab=GND}
C {devices/code} 500 -100 0 0 {name=MEAS only_toplevel=true value=\".meas tran q integ i(v.x1.vin)\"}
"
  p2s_fx_write [file join $lib k5 ngspice_state1 k5.state] [p2s_fx_state k5 {}]

  # ---- k6: what a state may hold
  p2s_fx_write [file join $lib k6 schematic k6.sch] "${H}N 500 -40 600 -40 {lab=#net1}
C {devices/vsource} 0 -10 0 0 {name=V1 value=1}
C {devices/gnd} 0 20 0 0 {name=g1 lab=GND}
C {devices/lab_pin} 0 -100 0 0 {name=l1 lab=M1}
C {devices/ammeter} 0 -70 0 0 {name=VM}
C {devices/lab_pin} 100 -100 0 0 {name=l2 lab=M1}
C {devices/res} 100 -70 0 0 {name=R1 value=1k m=1}
C {devices/gnd} 100 -40 0 0 {name=g2 lab=GND}
C {devices/lab_pin} 300 -100 0 0 {name=l3 lab=M1}
C {devices/ammeter} 300 -70 0 0 {name=VSW}
C {devices/res} 300 -10 0 0 {name=R2 value=1k m=1}
C {devices/gnd} 300 20 0 0 {name=g3 lab=GND}
C {devices/lab_pin} 500 -100 0 0 {name=l4 lab=M1}
C {devices/ammeter} 500 -70 0 0 {name=VB2}
C {devices/res} 500 -10 0 0 {name=RA value=1k m=1}
C {devices/gnd} 500 20 0 0 {name=g4 lab=GND}
C {devices/res} 600 -10 0 0 {name=RB value=2k m=1}
C {devices/gnd} 600 20 0 0 {name=g5 lab=GND}
"
  p2s_fx_write [file join $lib k6 ngspice_state1 k6.state] [string map [list \n \r\n] [p2s_fx_state k6 \
    {{name a expr i(VM) save 0 plot 1} {name b expr {v(m1) i(vb2) /} save 0 plot 0}} \
    "measurements {{name im kind avg analysis tran target i(VM) on 1}}\n" \
    {{type op enabled 1} {type dc enabled 1 source VSW start 0 stop 1 step 0.1} {type ac enabled 0} {type tran enabled 0}}]]

  # ---- k7: two instances of one name; a state that is not laid out one key to a line
  p2s_fx_write [file join $lib k7 schematic k7.sch] "${H}C {devices/vsource} 0 -10 0 0 {name=V1 value=1}
C {devices/lab_pin} 0 -40 0 0 {name=p1 lab=DA}
C {devices/gnd} 0 20 0 0 {name=g1 lab=GND}
C {devices/lab_pin} 100 -40 0 0 {name=l2 lab=DA}
C {devices/res} 100 -10 0 0 {name=R1 value=1k m=1}
C {devices/lab_pin} 100 20 0 0 {name=l3 lab=DB}
C {devices/lab_pin} 200 -40 0 0 {name=l4 lab=DB}
C {devices/res} 200 -10 0 0 {name=R2 value=1k m=1}
C {devices/gnd} 200 20 0 0 {name=g2 lab=GND}
C {devices/lab_pin} 300 -100 0 0 {name=l5 lab=DA}
C {devices/spice_probe_vdiff} 300 -80 0 0 {name=p1}
C {devices/lab_pin} 300 -60 0 0 {name=l6 lab=DB}
"
  p2s_fx_write [file join $lib k7 ngspice_state1 k7.state] "version 1 simulator ngspice
design {lib tlib cell k7 view schematic}
mykey {kept as it is}
analyses {{type op enabled 1}}
outputs {}
"

  # ---- blk4 and a bus of it
  p2s_fx_write [file join $lib blk4 schematic blk4.sch] "${H}C {devices/ipin} 0 -100 0 0 {name=p1 lab=IN}
C {devices/res} 0 -70 0 0 {name=R1 value=1k m=1}
C {devices/lab_pin} 0 -40 0 0 {name=l1 lab=MIDN}
C {devices/spice_probe} 0 -40 0 0 {name=pq attrs=\"\"}
C {devices/res} 0 -10 0 0 {name=R2 value=1k m=1}
C {devices/opin} 0 20 0 0 {name=p2 lab=OUT}
"
  p2s_fx_write [file join $lib blk4 symbol blk4.sym] [p2s_fx_blk_sym]
  p2s_fx_write [file join $lib k8 schematic k8.sch] "${H}C {devices/vsource} 0 -10 0 0 {name=V1 value=1}
C {devices/lab_pin} 0 -40 0 0 {name=l1 lab=VA}
C {devices/gnd} 0 20 0 0 {name=g1 lab=GND}
C {tlib/blk4} 300 -100 0 0 {name=x1\[1:0\]}
C {devices/lab_pin} 240 -100 0 0 {name=l2 lab=VA}
C {devices/gnd} 360 -100 0 0 {name=g2 lab=GND}
"
  p2s_fx_write [file join $lib k8 ngspice_state1 k8.state] [p2s_fx_state k8 {}]

  # ---- k9, k10, k11: text of the sheet that is no instance
  set body "C {devices/vsource} 0 -10 0 0 {name=V1 value=1}
C {devices/gnd} 0 20 0 0 {name=g1 lab=GND}
C {devices/lab_pin} 0 -100 0 0 {name=l1 lab=Q1}
C {devices/ammeter} 0 -70 0 0 {name=VQ}
C {devices/lab_pin} 0 -40 0 0 {name=l2 lab=Q2}
C {devices/res} 100 -70 0 0 {name=R1 value=1k m=1}
C {devices/lab_pin} 100 -100 0 0 {name=l3 lab=Q1}
C {devices/gnd} 100 -40 0 0 {name=g2 lab=GND}
"
  set head "v {xschem version=3.4.8RC file_version=1.3}\nG {}\nK {}\nV {}\n"
  p2s_fx_write [file join $lib k9 schematic k9.sch] "${head}S {.meas op ivq find i(VQ) at=0}\nF {}\nE {}\n$body"
  p2s_fx_write [file join $lib k9 ngspice_state1 k9.state] [p2s_fx_state k9 {} "variables_note {q2 is only a word here}\n"]
  p2s_fx_write [file join $lib k10 schematic k10.sch] "${head}S {.ic v(Q2)=0.5}\nF {}\nE {}\n$body"
  p2s_fx_write [file join $lib k10 ngspice_state1 k10.state] [p2s_fx_state k10 {}]
  p2s_fx_write [file join $lib k11 schematic k11.sch] "${H}B 2 300 -200 700 0 {flags=graph y1=0 y2=2 node=\"q2\"}\n$body"
  p2s_fx_write [file join $lib k11 ngspice_state1 k11.state] [p2s_fx_state k11 {}]
  return $wa
}
