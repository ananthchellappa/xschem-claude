v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
C {devices/vsource.sym} -600 60 0 0 {name=VCODE value=1}
C {devices/gnd.sym} -600 90 0 0 {name=l1 lab=0}
C {devices/lab_pin.sym} -600 30 0 0 {name=l2 sig_type=std_logic lab=CODE}
C {bb_adc8.sym} -100 0 0 0 {name=xadc}
C {devices/lab_pin.sym} -200 0 0 0 {name=l3 sig_type=std_logic lab=CODE}
C {devices/lab_pin.sym} 0 0 2 0 {name=l4 sig_type=std_logic lab=N[7:0]}
C {bb_load5.sym} 360 0 0 0 {name=xload}
C {devices/lab_pin.sym} 300 0 0 0 {name=l8 sig_type=std_logic lab=N[4:0]}
C {bb_adc8.sym} -100 200 0 0 {name=xadc2}
C {devices/lab_pin.sym} -200 200 0 0 {name=l9 sig_type=std_logic lab=CODE}
C {devices/lab_pin.sym} 0 200 2 0 {name=l10 sig_type=std_logic lab=E[7:0]}
C {bb_load5.sym} 360 200 0 0 {name=xload2}
C {devices/lab_pin.sym} 300 200 0 0 {name=l11 sig_type=std_logic lab=E[4:0]}
C {bb_load5.sym} 360 400 0 0 {name=xload3}
C {devices/lab_pin.sym} 300 400 0 0 {name=l12 sig_type=std_logic lab=U[4:0]}
C {devices/code.sym} 600 0 0 0 {name=STIM only_toplevel=false value=".tran 1n 10u
.options reltol=1e-4"}
