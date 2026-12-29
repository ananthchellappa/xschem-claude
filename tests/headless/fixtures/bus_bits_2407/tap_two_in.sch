v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
C {bb_load5.sym} 300 -100 0 0 {name=xload}
C {bb_load5.sym} 300 -200 0 0 {name=xload2}
N 0 0 190 0 {bus=true}
C {devices/lab_wire.sym} 60 0 0 0 {name=l3 sig_type=std_logic lab=U[4:0]}
C {devices/bus_tap.sym} 190 0 0 0 {name=ltap lab=[4:0]}
N 200 -10 200 -100 {bus=true}
N 200 -100 240 -100 {bus=true}
C {devices/bus_tap.sym} 120 0 0 0 {name=ltap2 lab=[4:0]}
N 130 -10 130 -200 {bus=true}
N 130 -200 240 -200 {bus=true}
