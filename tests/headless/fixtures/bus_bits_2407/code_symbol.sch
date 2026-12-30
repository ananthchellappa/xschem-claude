v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
C {bb_adc8.sym} -100 0 0 0 {name=xadc}
C {devices/lab_pin.sym} -200 0 0 0 {name=l2 sig_type=std_logic lab=CK}
C {devices/lab_pin.sym} 0 0 2 0 {name=l3 sig_type=std_logic lab=Q[7:0]}
C {bb_load5.sym} 300 200 0 0 {name=xload}
C {devices/lab_pin.sym} 240 200 0 0 {name=l4 sig_type=std_logic lab=U[4:0]}
C {bb_load5.sym} 300 400 0 0 {name=xload2}
C {devices/lab_pin.sym} 240 400 0 0 {name=l5 sig_type=std_logic lab=W[4:0]}
C {devices/code.sym} 500 0 0 0 {name=STIM only_toplevel=false value="* the block sets u and ck and reads q
.option temp=27"}
