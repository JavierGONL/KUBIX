########################################################
##                      ALTERA                         ##
########################################################
ALTERA_TOP         := $(TOP)
ALTERA_PINS_FILE   := boards/altera/altera.tcl
ALTERA_CONF_DEV    := EPCS16
ALTERA_FLASH_LOADER:= EP4CE10
ALTERA_INDEX_DEV   := 1
ALTERA_QUARTUS_SH  ?= $(call tool_path,$(ALTERA_BIN),quartus_sh)
ALTERA_QUARTUS_PGM ?= $(call tool_path,$(ALTERA_BIN),quartus_pgm)

syn_altera: $(ALTERA_TOP).qpf
	$(ALTERA_QUARTUS_SH) --flow compile $(ALTERA_TOP).qpf

$(ALTERA_TOP).qpf: $(ALTERA_PINS_FILE) $(OBJS)
	@printf '%s\n' \
	    'package require ::quartus::project' \
	    'project_new -overwrite $(ALTERA_TOP)' \
	    'set_global_assignment -name FAMILY {Cyclone IV E}' \
	    'set_global_assignment -name DEVICE EP4CE10E22C8' \
	    'set_global_assignment -name TOP_LEVEL_ENTITY $(ALTERA_TOP)' \
	    'set_global_assignment -name PROJECT_OUTPUT_DIRECTORY $(BUILD_DIR)' \
	    'set_global_assignment -name VERILOG_INPUT_VERSION VERILOG_2001' \
	    $(foreach f,$(OBJS),'set_global_assignment -name VERILOG_FILE $(f)') \
	    'source $(ALTERA_PINS_FILE)' \
	    'export_assignments' \
	    'project_close' \
	    > .init.tcl
	$(ALTERA_QUARTUS_SH) -t .init.tcl
	@rm -f .init.tcl

configure_altera:
	$(ALTERA_QUARTUS_PGM) -m JTAG -o "p;$(BUILD_DIR)/$(ALTERA_TOP).sof@$(ALTERA_INDEX_DEV)"

clean_altera:
	rm -rf db incremental_db $(BUILD_DIR) *.qpf *.qsf *.pin *.smsg *.done .init.tcl

$(ALTERA_TOP).qpf: | led_panel_assets
