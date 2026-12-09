.include "femtorv32.inc"

#################################################################################

# FemtoRV32 support library

# exit function.
# There is no LED register in the decoder address map, so the exit code
# cannot be displayed. Just stop the processor in an infinite loop.
.global exit
.type  exit, @function
exit:
	j exit

.global abort
.type   abort, @function
abort:	ebreak
	ret
