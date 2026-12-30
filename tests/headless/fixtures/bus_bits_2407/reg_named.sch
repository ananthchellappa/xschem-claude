v {xschem version=3.4.8RC file_version=1.3}
G {}
K {}
V {}
S {}
F {}
E {}
C {bb_load5.sym} 300 200 0 0 {name=xload}
C {devices/lab_pin.sym} 240 200 0 0 {name=l1 sig_type=std_logic lab=U[4:0] verilog_type=reg}
C {bb_load5.sym} 300 400 0 0 {name=xload2}
C {devices/lab_pin.sym} 240 400 0 0 {name=l2 sig_type=std_logic lab=W[4:0]}
C {devices/code.sym} 500 0 0 0 {name=STIM only_toplevel=false value="* the block drives u"}
