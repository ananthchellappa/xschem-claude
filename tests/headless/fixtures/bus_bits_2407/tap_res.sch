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
N 0 0 190 0 {bus=true}
C {devices/lab_wire.sym} 60 0 0 0 {name=l3 sig_type=std_logic lab=T[7:0]}
C {devices/bus_tap.sym} 190 0 0 0 {name=ltap lab=[7:6]}
N 200 -10 200 -70 {bus=true}
C {devices/res.sym} 200 -100 0 0 {name=RT[1:0] value=1k m=1}
C {devices/lab_pin.sym} 200 -130 0 0 {name=l4 sig_type=std_logic lab=0}
