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
C {bb_io4.sym} 0 0 0 0 {name=x2[3:0]}
C {devices/lab_pin.sym} -60 0 0 0 {name=l3 sig_type=std_logic lab=M[15:0]}
C {devices/noconn.sym} 60 -20 0 0 {name=lnq[3:0]}
C {devices/lab_pin.sym} 60 20 0 0 {name=l4 sig_type=std_logic lab=en}
C {bb_io4.sym} 0 200 0 0 {name=x3[3:0]}
C {devices/lab_pin.sym} -60 200 0 0 {name=l5 sig_type=std_logic lab=M[15:0]}
N 60 180 300 180 {}
C {devices/res.sym} 300 150 0 0 {name=R1 value=1k m=1}
C {devices/lab_pin.sym} 300 120 0 0 {name=l6 sig_type=std_logic lab=CODE}
C {devices/lab_pin.sym} 60 220 0 0 {name=l7 sig_type=std_logic lab=CODE}
