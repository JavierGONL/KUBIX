`timescale 1ns / 100ps

// Bench: SOC + modelo de SPI flash (lee flash.hex) + monitor del panel HUB75
module bench_quark_flash;

  localparam NCYCLES = 3_000_000;  // ~111 ms a 27 MHz; sube si el firmware no termina de pintar

  // ---------------- Reloj y reset ----------------
  reg clk = 1'b0;
  reg resetn = 1'b0;
  always #18.52 clk = ~clk;        // ~27 MHz

  // ---------------- Señales del SOC ----------------
  wire       LEDS, TXD, LP_CLK, LATCH, NOE;
  wire [4:0] ROW;
  wire [2:0] RGB0, RGB1;
  wire       spi_clk, spi_mosi, spi_cs_n, spi_miso;
  reg        RXD = 1'b1;           // UART en reposo

  SOC #(.UART_CLK_FREQ(27000000)) dut (
      .clk(clk),
      .resetn(resetn),
      .LEDS(LEDS),
      .RXD(RXD),
      .TXD(TXD),
      .LP_CLK(LP_CLK),
      .LATCH(LATCH),
      .NOE(NOE),
      .ROW(ROW),
      .RGB0(RGB0),
      .RGB1(RGB1),
      .spi_clk(spi_clk),
      .spi_mosi(spi_mosi),
      .spi_miso(spi_miso),
      .spi_cs_n(spi_cs_n)
  );

  bench_spi_flash_model flash_model (
      .CLK(spi_clk),
      .CS_N(spi_cs_n),
      .MOSI(spi_mosi),
      .MISO(spi_miso)
  );

  // ---------------- Monitor del panel ----------------
  integer latch_count = 0;
  integer r0_hits = 0, g0_hits = 0, b0_hits = 0;
  integer r1_hits = 0, g1_hits = 0, b1_hits = 0;

  always @(posedge LATCH) latch_count = latch_count + 1;

  always @(posedge LP_CLK) begin
    if (RGB0[0]) r0_hits = r0_hits + 1;
    if (RGB0[1]) g0_hits = g0_hits + 1;
    if (RGB0[2]) b0_hits = b0_hits + 1;
    if (RGB1[0]) r1_hits = r1_hits + 1;
    if (RGB1[1]) g1_hits = g1_hits + 1;
    if (RGB1[2]) b1_hits = b1_hits + 1;
  end

  task report;
    begin
      $display("------------- RESUMEN -------------");
      $display("Pulsos LATCH       : %0d", latch_count);
      $display("Activ. RGB0 R/G/B  : %0d / %0d / %0d", r0_hits, g0_hits, b0_hits);
      $display("Activ. RGB1 R/G/B  : %0d / %0d / %0d", r1_hits, g1_hits, b1_hits);
      if (latch_count == 0)
        $display("AVISO: no hay LATCH -> el escaneo no arranca (CPU parada o hub75 sin reloj)");
      else if ((r0_hits + r1_hits) > 0 && g0_hits + g1_hits + b0_hits + b1_hits == 0)
        $display("OK: el panel saca solo ROJO");
      else
        $display("AVISO: canales inesperados; revisa el firmware o la memoria del panel");
      $display("-----------------------------------");
    end
  endtask

  // ---------------- Secuencia principal ----------------
  initial begin
    $dumpfile("bench.vcd");
    $dumpvars(1, bench_quark_flash);

    repeat (100) @(posedge clk);
    resetn = 1'b1;
    repeat (NCYCLES) @(posedge clk);

    report;
    $finish;
  end

endmodule


// ============================================================
// Modelo de SPI flash, modo 0, comandos 0x03 y 0x0B.
// Carga flash.hex: un byte hexadecimal por línea, con "@20000"
// como primera línea para colocar el firmware en el offset 0x20000.
// ============================================================
module bench_spi_flash_model (
    input  wire CLK,
    input  wire CS_N,
    input  wire MOSI,
    output reg  MISO
);
  localparam SIZE = 1 << 22;       // 4 MB
  localparam PH_CMD = 2'd0, PH_ADDR = 2'd1, PH_DUMMY = 2'd2, PH_DATA = 2'd3;

  reg [7:0] mem [0:SIZE-1];
  integer   i;
  initial begin
    for (i = 0; i < SIZE; i = i + 1) mem[i] = 8'hFF;
    $readmemh("flash.hex", mem);
  end

  reg [1:0]  ph = PH_CMD;
  reg [4:0]  nb = 0;
  reg [7:0]  sh = 0;
  reg [7:0]  cmd = 0;
  reg [21:0] a = 0;                // dirección de byte (22 bits útiles)
  reg [7:0]  dout = 0;
  reg [2:0]  ob = 7;
  integer    nreads = 0;

  always @(negedge CS_N) begin
    ph = PH_CMD; nb = 0; sh = 0;
  end

  // Captura de comando y dirección (flanco de subida)
  always @(posedge CLK) begin
    if (!CS_N) begin
      case (ph)
        PH_CMD: begin
          sh = {sh[6:0], MOSI};
          nb = nb + 1;
          if (nb == 8) begin
            cmd = sh; nb = 0; ph = PH_ADDR;
          end
        end
        PH_ADDR: begin
          a  = {a[20:0], MOSI};
          nb = nb + 1;
          if (nb == 24) begin
            nb = 0;
            nreads = nreads + 1;
            if (nreads <= 4)
              $display("[flash] cmd=%h dir=%h t=%0t", cmd, a, $time);
            if (cmd == 8'h0B) begin
              ph = PH_DUMMY;
            end else if (cmd == 8'h03) begin
              ph = PH_DATA; dout = mem[a]; ob = 7;
            end else begin
              $display("[flash] AVISO: comando no soportado %h; ajusta el modelo", cmd);
              ph = PH_DUMMY;
            end
          end
        end
        PH_DUMMY: begin
          nb = nb + 1;
          if (nb == 8) begin
            nb = 0; ph = PH_DATA; dout = mem[a]; ob = 7;
          end
        end
        default: ;
      endcase
    end
  end

  // Salida de datos (flanco de bajada)
  always @(negedge CLK) begin
    if (!CS_N && ph == PH_DATA) begin
      MISO = dout[ob];
      if (ob == 0) begin
        a = a + 1;
        dout = mem[a];
        ob = 7;
      end else begin
        ob = ob - 1;
      end
    end
  end

endmodule
