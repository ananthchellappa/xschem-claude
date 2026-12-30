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
C {devices/lab_pin.sym} 0 0 2 0 {name=l3 sig_type=std_logic lab=d[7:0]}
C {bb_load5.sym} 300 200 0 0 {name=xload}
C {devices/lab_pin.sym} 240 200 0 0 {name=l4 sig_type=std_logic lab=~d[4:0]}
C {devices/noconn.sym} 240 300 0 0 {name=lnc[2:0]}
C {devices/lab_pin.sym} 240 300 0 0 {name=l5 sig_type=std_logic lab=d[7:5]}
