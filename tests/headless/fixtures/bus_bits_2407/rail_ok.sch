v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
C {bb_load5.sym} 300 -100 0 0 {name=xload}
C {devices/vsource.sym} 0 60 0 0 {name=VLO value=0}
C {devices/gnd.sym} 0 90 0 0 {name=l1 lab=0}
N 0 30 0 0 {}
N 0 0 60 0 {}
C {devices/lab_wire.sym} 30 0 0 0 {name=l2 sig_type=std_logic lab=LO}
N 140 -100 240 -100 {bus=true}
C {devices/lab_wire.sym} 180 -100 0 0 {name=l3 sig_type=std_logic lab=5*LO}
