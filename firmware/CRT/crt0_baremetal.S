.include "femtorv32.inc"

.text
.global _start
.type _start, @function

_start:
.option push
.option norelax
     li gp,IO_BASE       #   Base address of memory-mapped IO (UART_BASE = 0x00400000)
     li sp,0x00002000    #   Initialise SP at the top of the 8 kB baremetal RAM
.option pop

# TODO: clear BSS (for this we need a linker script that declares _edata)
#     la t1,_edata
#.L1: sw zero,0(t1)
#     addi t1,t1,4
#     bne t1,sp,.L1	

     call main
     tail exit
