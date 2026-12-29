v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
C {bb_adc8.sym} 0 0 0 0 {name=xadc}
C {devices/lab_pin.sym} -100 0 0 0 {name=l1 sig_type=std_logic lab=CODE}
C {devices/lab_pin.sym} 100 0 0 0 {name=l2 sig_type=std_logic lab=T[7:0]}
C {devices/res.sym} 300 0 0 0 {name=R6 value=1k m=1}
C {devices/lab_pin.sym} 300 -30 0 0 {name=l3 sig_type=std_logic lab=T[6]}
C {devices/lab_pin.sym} 300 30 0 0 {name=l4 sig_type=std_logic lab=VSS}
C {devices/res.sym} 500 0 0 0 {name=RL[1:0] value=1k m=1}
C {devices/lab_pin.sym} 500 -30 0 0 {name=l5 sig_type=std_logic lab=T[3:2]}
C {devices/lab_pin.sym} 500 30 0 0 {name=l6 sig_type=std_logic lab=VSS}
C {bb_adc8.sym} 0 200 0 0 {name=xadc2}
C {devices/lab_pin.sym} -100 200 0 0 {name=l7 sig_type=std_logic lab=CODE}
C {devices/lab_pin.sym} 100 200 0 0 {name=l8 sig_type=std_logic lab=A[3:0],B,C,E[1:0]}
C {bb_load5.sym} 0 400 0 0 {name=xload}
C {devices/lab_pin.sym} -60 400 0 0 {name=l9 sig_type=std_logic lab=5*LO}
C {devices/res.sym} 300 400 0 0 {name=RC[1:0] value=1k m=1}
C {devices/lab_pin.sym} 300 370 0 0 {name=l10 sig_type=std_logic lab=CODE}
C {devices/lab_pin.sym} 300 430 0 0 {name=l11 sig_type=std_logic lab=VSS}
