IVERILOG = iverilog
VVP = vvp
RISCV_AS = riscv64-unknown-elf-as
RISCV_OBJCOPY = riscv64-unknown-elf-objcopy
RISCV_FLAGS = -march=rv32i -mabi=ilp32
SRC = src/*.v
BUILD = build/sim

.PHONY: all cpu control clean assemble run_external
all: cpu control
assemble:
	$(RISCV_AS) $(RISCV_FLAGS) -o programs/first_program.o programs/first_program.S
	$(RISCV_OBJCOPY) -O binary -j .text programs/first_program.o programs/first_program.bin
	od -An -tx4 -v programs/first_program.bin | tr -s ' ' '\n' | sed '/^$$/d' > programs/first_program.hex

run_external: assemble
	mkdir -p $(BUILD)
	$(IVERILOG) -g2012 -o $(BUILD)/external_cpu_tb $(SRC) tb/tb_riscv_cpu_external.v
	$(VVP) $(BUILD)/external_cpu_tb

cpu:
	mkdir -p $(BUILD)
	$(IVERILOG) -o $(BUILD)/cpu_tb $(SRC) tb/tb_riscv_cpu.v
	$(VVP) $(BUILD)/cpu_tb

control:
	mkdir -p $(BUILD)
	$(IVERILOG) -o $(BUILD)/control_unit_tb src/control_unit.v tb/tb_control_unit.v
	$(VVP) $(BUILD)/control_unit_tb

clean:
	rm -f $(BUILD)/*
