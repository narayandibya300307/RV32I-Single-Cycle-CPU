IVERILOG = iverilog
VVP = vvp

SRC = src/*.v
BUILD = build/sim

.PHONY: all cpu control clean

all: cpu control

cpu:
	$(IVERILOG) -o $(BUILD)/cpu_tb $(SRC) tb/tb_riscv_cpu.v
	$(VVP) $(BUILD)/cpu_tb

control:
	$(IVERILOG) -o $(BUILD)/control_unit_tb src/control_unit.v tb/tb_control_unit.v
	$(VVP) $(BUILD)/control_unit_tb

clean:
	rm -f $(BUILD)/*
