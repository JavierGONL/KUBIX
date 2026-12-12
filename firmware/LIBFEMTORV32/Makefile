include ../makefile.inc

OBJECTS= femtorv32.o uart.o \
         virtual_io.o ps2_mouse.o i2s.o \
         wait_cycles.o microwait.o milliwait.o milliseconds.o \
         cycles_32.o cycles_64.o

all: $(RVGCC) libfemtorv32.a

libfemtorv32.a: $(OBJECTS)
	$(RVAR) rcs libfemtorv32.a $(OBJECTS)
	$(RVRANLIB) libfemtorv32.a

ps2_mouse.o: ps2_mouse.h HardwareConfig_bits.h

i2s.o: i2s/i2s.c i2s/i2s.h
	$(RVGCC) $(RVCFLAGS) $(RVUSERCFLAGS) -c $< -o $@
