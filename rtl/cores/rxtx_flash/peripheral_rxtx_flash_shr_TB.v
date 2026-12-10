`timescale 1ns / 1ps

// Testbench del wrapper (version PLACA, con shift >>1).
// Imita a la CPU: escribe la direccion (dispara lectura), espera rbusy,
// lee el dato. El wrapper instancia rxtx_flash_shr (corrige el corrimiento).
//
// NOTA: en simulacion la Flash falsa (spiflash.v) es ideal y NO corre el
// dato; por eso el shift >>1 hace que el valor simulado salga desplazado.
// El shift es correcto SOLO contra la Flash fisica. Aqui el TB sirve para
// comprobar la integracion de bus (cs/addr/rd/wr/d_out/rbusy), no el valor.

module peripheral_rxtx_flash_shr_TB;
   reg         clk;
   reg         reset;
   reg  [31:0] d_in;
   reg         cs;
   reg  [4:0]  addr;
   reg         rd;
   reg         wr;
   wire [31:0] d_out;
   wire        rbusy;
   wire        MOSI, SCLK, CS_flash, MISO;

   peripheral_rxtx_flash uut (
      .clk(clk), .reset(reset), .d_in(d_in), .cs(cs), .addr(addr),
      .rd(rd), .wr(wr), .d_out(d_out), .rbusy(rbusy),
      .MOSI(MOSI), .SCLK(SCLK), .CS_flash(CS_flash), .MISO(MISO)
   );

   pullup(MISO);
   spiflash flash (.csb(CS_flash), .clk(SCLK), .io0(MOSI), .io1(MISO), .io2(), .io3());

   initial clk = 0;
   always #10 clk = ~clk;

   initial begin
      $dumpfile("peripheral_rxtx_flash_shr_TB.vcd");
      $dumpvars(-1, uut);
      $dumpvars(-1, flash);

      reset = 1; cs = 0; wr = 0; rd = 0; d_in = 0; addr = 0;
      repeat (3) @(posedge clk);
      reset = 0;
      repeat (2) @(posedge clk);

      // --- la CPU escribe la direccion 0 en ADDR (0x00) -> dispara ---
      @(posedge clk);
      cs = 1; wr = 1; addr = 5'h00; d_in = 32'd0;
      @(posedge clk);
      @(posedge clk);
      cs = 0; wr = 0; addr = 0; d_in = 0;

      // --- espera a que termine: sondea DONE (0x08), como hara el C ---
      begin : poll_done
         integer k;
         reg listo;
         listo = 0;
         for (k = 0; k < 2000 && !listo; k = k + 1) begin
            cs = 1; rd = 1; addr = 5'h08;
            @(posedge clk);          // d_out se registra con DONE
            @(posedge clk);
            if (d_out[0]) listo = 1;
         end
      end
      cs = 0; rd = 0; addr = 0;
      repeat (2) @(posedge clk);

      // --- la CPU lee DATA (0x04) ---
      cs = 1; rd = 1; addr = 5'h04;
      @(posedge clk);   // d_out se registra
      @(posedge clk);
      $display("DATA leido (placa, con shift) = %h", d_out);
      cs = 0; rd = 0; addr = 0;

      repeat (5) @(posedge clk);
      $finish;
   end

   initial begin #3000000 $display("TIMEOUT"); $finish; end
endmodule
