########################################################
##  EFINIX - ECB_T20_T113
########################################################

EFINIX_DIR ?= boards/efinix
EFINIX_XML ?= $(EFINIX_DIR)/$(TOP).xml
EFINIX_SDC ?= $(EFINIX_DIR)/$(TOP).sdc

.PHONY: create_files synth_efinix place_and_route_efinix bitstream_efinix configure_efinix clean_efinix

create_files:
	$(EFINITY_HOME)/bin/python3 $(EFINIX_DIR)/femtorv32.py

synth_efinix: create_files
	$(EFINITY_HOME)/bin/efx_map --project "$(TOP)" --root "$(TOP)" --write-efx-verilog "outflow/$(TOP).map.v" --write-premap-module "outflow/$(TOP).elab.vdb" --binary-db "outflow/$(TOP).vdb" --device "T20Q144" --family "Trion" --veri_option "verilog_mode=verilog_2k,vhdl_mode=vhdl_2008" --work-dir "work_syn" --output-dir "outflow" --project-xml "$(EFINIX_XML)" --I "."

place_and_route_efinix: synth_efinix
	$(EFINITY_HOME)/bin/python3 "$(EFINITY_HOME)/scripts/efx_run_pt.py" "$(TOP)" "Trion" "T20Q144"
	$(EFINITY_HOME)/bin/efx_pnr --circuit "$(TOP)" --family "Trion" --device "T20Q144" --operating_conditions "C3" --pack --place --vdb_file "outflow/$(TOP).vdb" --use_vdb_file "on" --place_file "outflow/$(TOP).place" --route_file "outflow/$(TOP).route" --sdc_file "$(EFINIX_SDC)" --sync_file "outflow/$(TOP).interface.csv" --seed "1" --placer_effort_level "2" --max_threads "-1" --print_critical_path "10" --work_dir "work_pnr" --output_dir "outflow" --timing_analysis "on" --load_delay_matrix
	$(EFINITY_HOME)/bin/efx_pnr --circuit "$(TOP)" --family "Trion" --device "T20Q144" --operating_conditions "C3" --route --vdb_file "outflow/$(TOP).vdb" --use_vdb_file "on" --place_file "outflow/$(TOP).place" --route_file "outflow/$(TOP).route" --sdc_file "$(EFINIX_SDC)" --sync_file "outflow/$(TOP).interface.csv" --seed "1" --placer_effort_level "2" --max_threads "-1" --print_critical_path "10" --work_dir "work_pnr" --output_dir "outflow" --timing_analysis "on" --load_delay_matrix

bitstream_efinix: place_and_route_efinix
	$(EFINITY_HOME)/bin/efx_pgm --source "work_pnr/$(TOP).lbf" --dest "outflow/$(TOP).hex" --device "T20Q144" --family "Trion" --periph "outflow/$(TOP).lpf" --interface_designer_settings "outflow/$(TOP)_or.ini" --enable_external_master_clock "off" --oscillator_clock_divider "DIV8" --active_capture_clk_edge "posedge" --spi_low_power_mode "on" --io_weak_pullup "on" --enable_roms "smart" --mode "active" --width "1" --release_tri_then_reset "on"

configure_efinix: bitstream_efinix
	openFPGALoader -b trion_t120_bga576  outflow/$(TOP).bit

clean_efinix:
	rm -rf work_pnr work_pt work_syn outflow $(TOP).peri.xml
