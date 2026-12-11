all: ram
 
gates.json: gates.v
	yosys -p "read_verilog gates.v; synth_gowin -top top -json gates.json"

gates_pnr.json: gates.json gates.cst
	nextpnr-himbaechel --json gates.json  --write gates_pnr.json  --device GW2AR-LV18QN88C8/I7  --vopt family=GW2A-18C  --vopt cst=gates.cst  --freq 27

gates.fs: gates_pnr.json
	gowin_pack -d GW2A-18C -o gates.fs  gates_pnr.json

ram: gates.fs
	openFPGALoader -b tangnano20k gates.fs

flash: gates.fs
	openFPGALoader -b tangnano20k -f gates.fs

clean:
	rm gates.json
	rm gates_pnr.json
	rm gates.fs
