all: ram
 
srff.json: srff.v
	yosys -p "read_verilog srff.v; synth_gowin -top top -json srff.json"

srff_pnr.json: srff.json srff.cst
	nextpnr-himbaechel --json srff.json  --ignore-loops  --write srff_pnr.json  --device GW2AR-LV18QN88C8/I7  --vopt family=GW2A-18C  --vopt cst=srff.cst  --freq 27

srff.fs: srff_pnr.json
	gowin_pack -d GW2A-18C -o srff.fs  srff_pnr.json

ram: srff.fs
	openFPGALoader -b tangnano20k srff.fs

flash: srff.fs
	openFPGALoader -b tangnano20k -f srff.fs

clean:
	rm srff.json
	rm srff_pnr.json
	rm srff.fs
