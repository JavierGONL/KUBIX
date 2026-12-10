########################################################
##  GOWIN - Tang Nano 20K / Primer 25K (flujo gw_sh)
########################################################

GOWIN_BOARD ?= nano_20k

ifeq ($(GOWIN_BOARD),nano_20k)
    DEVICE = GW2AR-LV18QN88C8/I7
    FAMILY = GW2AR-18C
    GOWIN_CST = boards/gowin/sipeed_tang_nano_20k.cst
    GOWIN_SDC = boards/gowin/sipeed_tang_nano_20k.sdc
else ifeq ($(GOWIN_BOARD),primer_25k)
    DEVICE = GW5A-LV25MG121NC1/I0
    FAMILY = GW5A-25A
    GOWIN_CST = boards/gowin/sipeed_tang_primer_25k.cst
    GOWIN_SDC = boards/gowin/sipeed_tang_primer_25k.sdc
else
    $(error GOWIN_BOARD=$(GOWIN_BOARD) no válido. Usa: nano_20k o primer_25k)
endif

.PHONY: del_tcl_script configure configure_tang_nano_20k clean_gowin

del_tcl_script:
	rm -rf $(TCL_SCRIPT)

$(TCL_SCRIPT): del_tcl_script
	@echo "# Script TCL generado automáticamente desde Makefile" > $@
	@echo "# Fecha: $$(date)" >> $@
	@echo "" >> $@
	@echo "# Configurar dispositivo" >> $@
	@echo "set_device -name $(FAMILY) $(DEVICE)" >> $@
	@echo "" >> $@
	@echo "add_file $(GOWIN_CST)" >> $@
	@echo "add_file $(GOWIN_SDC)" >> $@
	@echo "" >> $@
	@echo "# Agregar archivos fuente" >> $@
	@for file in $(COMM_OBJS); do \
		echo "add_file -type verilog $$file" >> $@; \
	done
	@echo "" >> $@
	@echo "# Configurar opciones del proyecto" >> $@
	@echo "set_option -use_mspi_as_gpio 1" >> $@
ifeq ($(GOWIN_BOARD),nano_20k)
	@echo "set_option -use_sspi_as_gpio 1" >> $@
else
	@echo "set_option -use_i2c_as_gpio 1" >> $@
endif
	@echo "set_option -use_ready_as_gpio 1" >> $@
	@echo "set_option -use_done_as_gpio 1" >> $@
ifeq ($(GOWIN_BOARD),primer_25k)
	@echo "set_option -use_cpu_as_gpio 1" >> $@
endif
	@echo "set_option -rw_check_on_ram 1" >> $@
	@echo "run all" >> $@

configure: impl/pnr/project.fs
	sudo openFPGALoader -b tangprimer20k -m impl/pnr/project.fs

# El proyecto Gowin produce siempre impl/pnr/project.fs.
impl/pnr/project.fs: $(TCL_SCRIPT) $(COMM_OBJS)
	gw_sh $(TCL_SCRIPT)

configure_tang_nano_20k: clean_gowin impl/pnr/project.fs
	openFPGALoader --cable ft2232 --bitstream ./impl/pnr/project.fs

clean_gowin:
	rm -rf impl
