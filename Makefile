# Simulate the 8-bit ALU with GHDL
#   make        -> analyze, elaborate and run the testbench
#   make wave   -> same, and dump a VCD waveform (alu.vcd) for GTKWave
#   make clean  -> remove generated files

GHDL     ?= ghdl
STD      := --std=08
SRC      := src/alu_behavioral.vhd src/alu_structural.vhd
TB       := tb/tb_alu.vhd
TOP      := tb_alu

.PHONY: all analyze sim wave clean

all: sim

analyze:
	$(GHDL) -a $(STD) $(SRC) $(TB)

sim: analyze
	$(GHDL) -e $(STD) $(TOP)
	$(GHDL) -r $(STD) $(TOP)

wave: analyze
	$(GHDL) -e $(STD) $(TOP)
	$(GHDL) -r $(STD) $(TOP) --vcd=alu.vcd

clean:
	$(GHDL) --clean $(STD) || true
	rm -f *.cf *.o *.vcd *.ghw $(TOP)
