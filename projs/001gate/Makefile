all: ram
 
gate.json: gate.v
	yosys -p "read_verilog gate.v; synth_gowin -top top -json gate.json"

gate_pnr.json: gate.json gate.cst
	nextpnr-himbaechel --json gate.json  --write gate_pnr.json  --device GW2AR-LV18QN88C8/I7  --vopt family=GW2A-18C  --vopt cst=gate.cst  --freq 27

gate.fs: gate_pnr.json
	gowin_pack -d GW2A-18C -o gate.fs  gate_pnr.json

ram: gate.fs
	openFPGALoader -b tangnano20k gate.fs

flash: gate.fs
	openFPGALoader -b tangnano20k -f gate.fs

clean:
	rm gate.json
	rm gate_pnr.json
	rm gate.fs
