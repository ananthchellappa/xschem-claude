v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
C {devices/vsource.sym} -300 60 0 0 {name=VCODE value=13}
C {devices/gnd.sym} -300 90 0 0 {name=l1 lab=0}
N -300 30 -300 0 {}
N -300 0 -200 0 {}
C {devices/lab_wire.sym} -260 0 0 0 {name=l2 sig_type=std_logic lab=CODE}
C {bb_adc8.sym} -100 0 0 0 {name=xadc}
N 0 0 400 0 {bus=true}
C {bb_load8.sym} 460 0 0 0 {name=xload8}
C {devices/bus_tap.sym} 190 0 0 0 {name=ltap lab=[4:0]}
N 200 -10 200 -100 {bus=true}
N 200 -100 240 -100 {bus=true}
C {bb_load5.sym} 300 -100 0 0 {name=xload}
C {devices/lab_wire.sym} 60 0 0 0 {name=l3 sig_type=std_logic lab=B[7:0]}
