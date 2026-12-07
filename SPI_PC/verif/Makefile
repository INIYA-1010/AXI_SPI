#=============================================================
# Project    : SPI_PC Verification
# Simulator  : Icarus Verilog
# Wave Viewer: GTKWave
#=============================================================

#--------------------- Configuration -------------------------#
TOP        := m1
FILELIST   := ../filelist/filelist.f
VCD        := spi_wave.vcd

IVERILOG   := iverilog
VVP        := vvp
GTKWAVE    := gtkwave

#----------------------- Targets -----------------------------#
.PHONY: all compile sim wave clean rebuild help

all: compile sim

compile:
	@echo "=============================================="
	@echo " Compiling RTL and Testbench"
	@echo "=============================================="
	@$(IVERILOG) -f $(FILELIST) -o $(TOP)
	@echo "[OK] Compilation Successful"

sim:
	@echo "=============================================="
	@echo " Running Simulation"
	@echo "=============================================="
	@$(VVP) $(TOP)
	@echo "[OK] Simulation Completed"

wave:
	@echo "Opening GTKWave..."
	@$(GTKWAVE) $(VCD)

clean:
	@echo "Removing generated files..."
	@rm -f $(TOP) *.vcd

rebuild: clean all

help:
	@echo ""
	@echo "Available Targets"
	@echo "-----------------------------"
	@echo " make          Compile + Simulate"
	@echo " make compile  Compile RTL"
	@echo " make sim      Run Simulation"
	@echo " make wave     Open GTKWave"
	@echo " make clean    Remove generated files"
	@echo " make rebuild  Clean + Compile + Simulate"
