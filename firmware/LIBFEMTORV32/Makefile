include ../makefile.inc

OBJECTS= femtorv32.o uart.o \
         virtual_io.o \
         wait_cycles.o microwait.o milliwait.o milliseconds.o \
         cycles_32.o cycles_64.o

all: $(RVGCC) libfemtorv32.a

libfemtorv32.a: $(OBJECTS)
	$(RVAR) cq libfemtorv32.a $(OBJECTS)
	$(RVRANLIB) libfemtorv32.a
