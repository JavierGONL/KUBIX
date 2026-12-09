VERILOG=../../RTL/DEVICES/HardwareConfig_bits.v

# C/C++ header #####################################################
cat > HardwareConfig_bits.h << EOF
/* Constants for memory-mapped IO registers.                      */
/* Automatically extracted from RTL/DEVICES/HardwareConfig_bits.v */
/* Decoder address scheme: each device gets a 64KB aligned base. */

EOF

cat $VERILOG | grep localparam \
             | sed -e 's|;||g' \
             | awk '{printf "#define %s %s\n", $2, $4}' \
	     >> HardwareConfig_bits.h
	     
# ASM header #####################################################

cat > HardwareConfig_bits.inc << EOF

# Constants for memory-mapped IO registers.                      
# Decoder address scheme: each device gets a 64KB aligned base address.

EOF

cat $VERILOG | grep localparam \
             | sed -e 's|;||g' \
             | awk '{printf ".equ %s, %s\n", $2, $4}' \
	     >> HardwareConfig_bits.inc

cat >> HardwareConfig_bits.inc << EOF

#################################################################
# Full register addresses (base + offset)
# Format: BASE + OFFSET

EOF

cat $VERILOG | grep localparam \
             | sed -e 's|;||g' \
             | awk -v base=0x00400000 '/_BASE/ { printf ".equ %s, %s + %s\n", $2, base, $4; base = base + 0x10000 } \
	     >> HardwareConfig_bits.inc

cat >> HardwareConfig_bits.inc << EOF

#################################################################
# Backward compatibility aliases for old one-hot based code
.equ IO_XXX, BASE_OFFSET

#################################################################
EOF
