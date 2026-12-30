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
C {devices/lab_pin.sym} 0 0 2 0 {name=l4 sig_type=std_logic lab=a[7:0]}
C {bb_load5.sym} 360 0 0 0 {name=xload}
C {devices/lab_pin.sym} 300 0 0 0 {name=l8 sig_type=std_logic lab=a[7:3]}
C {devices/res.sym} 150 230 0 0 {name=R1 value=1k m=1}
C {devices/lab_pin.sym} 150 200 0 0 {name=l9 sig_type=std_logic lab=a[7]}
C {devices/lab_pin.sym} 150 260 0 0 {name=l10 sig_type=std_logic lab=0}
