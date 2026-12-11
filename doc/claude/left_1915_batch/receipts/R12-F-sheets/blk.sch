v {xschem version=3.4.8RC file_version=1.3}
G {}
K {type=subcircuit
format="@name @pinlist @symname"
template="name=x1"
}
V {}
S {}
E {}
C {devices/iopin.sym} -200 0 0 0 {name=pA lab=A}
C {devices/iopin.sym} -200 40 0 0 {name=pB lab=B}
C {devices/res.sym} 0 0 0 0 {name=R1 value=1k m=1}
C {devices/lab_pin.sym} 0 -30 0 0 {name=l1 lab=A}
C {devices/lab_pin.sym} 0 30 0 0 {name=l2 lab=B}
