TERMS=/dev/ttyUSB1 /dev/ttyUSB0 

libs: 
	  # (cd LIBFEMTOGL;   make clean all) # Compile graphic library
	  (cd LIBFEMTORV32; make clean all) # Compile hardware support lib
	  (cd LIBFEMTOC;    make clean all) # Compile lib with printf() replacement function
	  (cd CRT;          make clean all) # Compile C runtime for baremetal
	  @echo ==== Generated femtorv32 libs.

terminal:
	  for i in $(TERMS); do picocom -b 57600 $$i --imap lfcrlf,crcrlf --omap delbs,crlf --send-cmd "ascii-xfr -s -l 30 -n"; done
