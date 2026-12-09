# ==========================================================================
#  Makefile principal
#  Los targets de cada board están en boards/*.mk (se incluyen automáticamente)
#  Uso: make <target>
# ==========================================================================

all: sim_quark

EFINITY_HOME   ?= /opt/efinity/2023.2
EFXPT_HOME      = $(EFINITY_HOME)/pt
GOWIN_OPEN_BIN ?=
OSS_CAD_BIN    ?=
ALTERA_BIN     ?=

tool_path = $(if $(1),$(1)/)$(2)

# ---- Proyecto ---------------------------------------------------------------
TARGET     = SOC
TOP        = SOC
TCL_SCRIPT = auto_generated.tcl

BUILD_DIR           ?= build
SIM_QUARK_BUILD_DIR ?= $(BUILD_DIR)/sim_quark
GTKWAVE             ?= gtkwave

# ---- Librerías de simulación -----------------------------------------------
ECP5_SIM_CELLS  = $(shell yosys-config --datdir/ecp5/cells_sim.v)
ECP5_SIM_CELLS += $(shell yosys-config --datdir/ecp5/cells_bb.v)
ICE40_SIM_CELLS = $(shell yosys-config --datdir/ice40/cells_sim.v)
EFINIX_SIM_CELLS = sim_models_efx/efx_ff.v sim_models_efx/efx_dpram_5k.v sim_models_efx/efx_ram_5k.v sim_models_efx/efx_lut4.v sim_models_efx/efx_add.v sim_models_efx/efx_gbufce.v

# ---- Fuentes comunes --------------------------------------------------------
# Sólo los periféricos usados por SOC.v: CPU, UART, HUB75, RAM y SPI flash.
COMM_OBJS += cores/cpu/femtorv32_quark_un_irq.v
COMM_OBJS += cores/uart/perip_uart.v
COMM_OBJS += cores/uart/uart.v
COMM_OBJS += cores/bram/bram.v

LED_PANEL_DIR  = cores/hub75/
LED_PANEL_OBJS = delay_unit.v hub75.v panel_memory.v panel_pwm.v scan_counter.v
COMM_OBJS += $(addprefix $(LED_PANEL_DIR)/,$(LED_PANEL_OBJS))

COMM_OBJS += SOC.v
COMM_OBJS += cores/spi_flash/MappedSPIFlash.v
COMM_OBJS += cores/spram/ice40up5k_spram.v

OBJS += $(COMM_OBJS)

FLASH_OBJS  = $(COMM_OBJS)
# COMM_OBJS already includes the HUB75 sources, so nothing extra here.
SIM_OBJS    =
# Simulations use the generic bram model (no ICE_BREAKER), so the iCE40
# SPRAM wrapper (which needs the SB_SPRAM256KA primitive) is not needed.
SIM_DUT_OBJS = $(filter-out cores/spram/ice40up5k_spram.v,$(COMM_OBJS))

.PHONY: sim_quark sim_irq sim_quark_flash sim_verilator sim_post_syn_quark sim_post_syn_quark_efx svg svg_flash configure clean

# ---- Simulación -------------------------------------------------------------
sim_quark:
	mkdir -p "$(SIM_QUARK_BUILD_DIR)"
	iverilog -g2012 -DBENCH -s bench -o "$(SIM_QUARK_BUILD_DIR)/sim_quark" bench_quark.v $(SIM_DUT_OBJS)
	vvp "$(SIM_QUARK_BUILD_DIR)/sim_quark" +VCD=$(SIM_QUARK_BUILD_DIR)/bench.vcd
	$(GTKWAVE) "$(SIM_QUARK_BUILD_DIR)/bench.vcd"

sim_irq:
	rm -f a.out *.vcd
	iverilog -DBENCH  bench_quark_irq.v $(OBJS)
	vvp a.out
	gtkwave bench.vcd

sim_quark_flash:
	rm -f a.out *.vcd
	iverilog -g2012 -DBENCH -DSIM -DPASSTHROUGH_PLL -DBOARD_FREQ=27 -DCPU_FREQ=27 -o bench_quark_flash.out bench_quark_flash.v $(SIM_DUT_OBJS) $(SIM_OBJS)
	vvp bench_quark_flash.out
	gtkwave bench.vcd

sim_verilator:
	verilator -CFLAGS '-I../libfemtorv32/ -DSTANDALONE_FEMTOELF' -DBENCH -DBOARD_FREQ=10 -DCPU_FREQ=10 -DPASSTHROUGH_PLL -Wno-fatal \
	--top-module SOC -cc -exe sim_main.cpp libfemtorv32/femto_elf.c soc_femto.v
	cd obj_dir; make -f VSOC.mk
	obj_dir/VSOC

## ---------------------
## post-synth simulation
## ---------------------
sim_post_syn_quark: $(OBJS)
	rm -f *vpp
	yosys -v3 -l synth.log -p ' synth_ecp5 -top $(TOP) -json $(TOP).json; write_verilog -attr2comment $(TOP)_synth.v' ${OBJS}
	iverilog -g2012 -DSYNTH -o $@_PS.vpp -s bench  bench_quark.v $(TOP)_synth.v $(ECP5_SIM_CELLS)
	vvp $@_PS.vpp
	gtkwave bench.vcd &

sim_post_syn_quark_efx: $(OBJS)
	rm -f *vpp *.vcd
	yosys -v3 -l synth.log -p ' synth_efinix -top SOC -json $(TOP).json; write_verilog -attr2comment $(TOP)_synth.v' ${OBJS}
	iverilog -DSYNTH -o $@_PS.vpp -s $(TARGET)_TB $(TARGET)_TB.v $(TOP)_synth.v $(EFINIX_SIM_CELLS)
	vvp $@_PS.vpp
	gtkwave $(TARGET)_TB.vcd

# ---- Esquemáticos -----------------------------------------------------------
svg: $(OBJS)
	yosys -p "prep -top ${TARGET}; write_json ${TARGET}.json" -DPASSTHROUGH_PLL -DBOARD_FREQ=27 -DCPU_FREQ=27  ${OBJS}
	netlist2svg ${TARGET}.json -o ${TARGET}.svg
	yosys -p "prep -top ${TARGET} -flatten; write_json ${TARGET}_flat.json" ${OBJS}
	netlist2svg ${TARGET}_flat.json -o ${TARGET}_flat.svg

svg_flash: $(FLASH_OBJS)
	yosys -p "prep -top ${TARGET}; write_json ${TARGET}.json" -DPASSTHROUGH_PLL -DBOARD_FREQ=27 -DCPU_FREQ=27  ${FLASH_OBJS}
	netlistsvg ${TARGET}.json -o ${TARGET}_flash.svg
	yosys -p "prep -top ${TARGET} -flatten; write_json ${TARGET}_flat.json" ${FLASH_OBJS}
	netlistsvg ${TARGET}_flat.json -o ${TARGET}_flat_flash.svg

# ---- Genérico ---------------------------------------------------------------
configure: ${TARGET}.fs
	sudo openFPGALoader -b tangprimer20k -m impl/pnr/project.fs

clean: clean_efinix_flash clean_efinix clean_gowin
	rm -rf impl obj_dir *svg a.out *.vcd *.json *.bit build

# ---- Targets de cada board --------------------------------------------------
include $(wildcard boards/*/*.mk)
