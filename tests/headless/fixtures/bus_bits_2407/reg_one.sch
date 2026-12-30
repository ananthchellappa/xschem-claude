v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
C {devices/res.sym} 400 0 0 0 {name=R1 value=1k m=1}
C {devices/lab_pin.sym} 400 -30 0 0 {name=l1 sig_type=std_logic lab=u1 verilog_type=reg}
C {devices/lab_pin.sym} 400 30 0 0 {name=l2 sig_type=std_logic lab=VSS}
C {devices/res.sym} 600 0 0 0 {name=R2 value=1k m=1}
C {devices/lab_pin.sym} 600 -30 0 0 {name=l3 sig_type=std_logic lab=w1}
C {devices/lab_pin.sym} 600 30 0 0 {name=l4 sig_type=std_logic lab=VSS}
C {bb_adc8.sym} -100 200 0 0 {name=xadc}
C {devices/lab_pin.sym} -200 200 0 0 {name=l11 sig_type=std_logic lab=ck1 verilog_type=reg}
C {devices/lab_pin.sym} 0 200 2 0 {name=l12 sig_type=std_logic lab=Q[7:0]}
C {bb_adc8.sym} -100 400 0 0 {name=xadc2}
C {devices/lab_pin.sym} -200 400 0 0 {name=l13 sig_type=std_logic lab=ck2}
C {devices/lab_pin.sym} 0 400 2 0 {name=l14 sig_type=std_logic lab=Q[7:0]}
