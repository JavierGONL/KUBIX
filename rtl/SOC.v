`timescale 1ns / 1ps
module SOC #(
    parameter UART_CLK_FREQ = 27000000,
`ifdef ICE_BREAKER
    parameter UART_BAUD     = 57600
`else
    parameter UART_BAUD     = 115200
`endif
) (
    input             clk,
    input             resetn,

    // LEDS
    output wire       LEDS,

    // UART
    input             RXD,
    output            TXD,

    // Hub75
    output            LP_CLK,
    output            LATCH,
    output            NOE,
    output      [4:0] ROW,
    output      [2:0] RGB0,
    output      [2:0] RGB1,

    // SPI flash
    output            spi_clk,
    output            spi_mosi,
    input             spi_miso,
    output            spi_cs_n,

`ifndef ICEBREAKER_I2S
    // NES
    output       nes_latch,
    output       nes_clock,
    input        nes_data,
`endif

    // PS2 keyboard
    input        ps2_clk,
    input        ps2_dat,

`ifdef ICEBREAKER_I2C
    inout        i2c_scl,
    inout        i2c_sda
`elsif ICEBREAKER_I2S
    // I2S audio (MAX98357A)
    output       i2s_bclk,
    output       i2s_lrclk,
    output       i2s_sd
`else
    // PS2 mouse (open drain)
    inout        ps2_clk_m,
    inout        ps2_dat_m
`endif
);

  wire [31:0] mem_addr;
  reg  [31:0] mem_rdata;
  wire        mem_rstrb;
  wire [31:0] mem_wdata;
  wire [ 3:0] mem_wmask;
  reg  [ 9:0] cs;
  wire        wr = |mem_wmask;
  wire        rd = mem_rstrb;
  wire [31:0] nes_dout;
  wire nes_interrupt_request;
  wire [31:0] ps2_dout;
  wire ps2_interrupt_request;

  // IRQ del CPU: OR de las fuentes de interrupción
  wire cpu_interrupt_request = nes_interrupt_request | ps2_interrupt_request;

  // ============== Power-on reset ==============
  // Keep the CPU and peripherals in reset for a few cycles after the FPGA is
  // configured, or after the reset button is released.
  reg [4:0] reset_cnt  = 5'd0;
  reg       cpu_resetn = 1'b0;
  always @(posedge clk) begin
    if (!resetn) begin
      reset_cnt  <= 5'd0;
      cpu_resetn <= 1'b0;
    end else if (reset_cnt != 5'd31) begin
      reset_cnt  <= reset_cnt + 5'd1;
      cpu_resetn <= 1'b0;
    end else begin
      cpu_resetn <= 1'b1;
    end
  end

  // ============== FLASH mapeada en memoria ==============
  // Ventana: 0x0080_0000 - 0x00BF_FFFF (4 MB)
  // word_address = mem_addr[21:2] (palabras de 32 bits)
  // rbusy = 1 mientras la transacción SPI está en curso
  // =====================================================
  localparam [31:0] SPI_FLASH_BASE     = 32'h0080_0000;
  localparam [31:0] FLASH_CODE_OFFSET  = 32'h0002_0000;
  localparam [31:0] FLASH_RESET_ADDR   = SPI_FLASH_BASE + FLASH_CODE_OFFSET;

  wire        flash_sel = (mem_addr[31:22] == SPI_FLASH_BASE[31:22]);
  wire        flash_rstrb = flash_sel & mem_rstrb;
  wire [31:0] flash_rdata;
  wire        flash_rbusy;

  // Flash de arranque: MappedSPIFlash (flash interna de la placa).
  MappedSPIFlash flash (
      .clk(clk),
      .rstrb(flash_rstrb),
      .word_address(mem_addr[21:2]),
      .rdata(flash_rdata),
      .rbusy(flash_rbusy),
      .CLK(spi_clk),
      .CS_N(spi_cs_n),
      .MOSI(spi_mosi),
      .MISO(spi_miso)
  );

  FemtoRV32 #(
      .RESET_ADDR(FLASH_RESET_ADDR)
  ) CPU (
      .clk(clk),
      .reset(cpu_resetn),
      .mem_addr(mem_addr),
      .mem_rdata(mem_rdata),
      .mem_rstrb(mem_rstrb),
      .mem_wdata(mem_wdata),
      .mem_wmask(mem_wmask),
      .mem_rbusy(flash_rbusy),
      .mem_wbusy(1'b0),
      .interrupt_request(cpu_interrupt_request)
  );

`ifdef ICEBREAKER_I2S
  // I2S ocupa los tres pines del mando. Devolver el estado sin pulsaciones.
  assign nes_dout = 32'b0;
  assign nes_interrupt_request = 1'b0;
`else
  peripheral_nes #(
      .CLK_FREQ(UART_CLK_FREQ)
    ) nes0 (
      .clk(clk),
      .reset(!cpu_resetn),
      .d_in(mem_wdata[15:0]),
      .cs(cs[9]),
      .addr(mem_addr[4:0]),
      .rd(rd),
      .wr(wr),
      .d_out(nes_dout),
      .nes_latch(nes_latch),
      .nes_clock(nes_clock),
      .nes_data(nes_data),
      .interrupt_request(nes_interrupt_request)
    );
`endif

  // AV = ciclos de clk por periodo del PS/2 mas lento (10 kHz). Se deriva de
  // la frecuencia real del reloj del SoC (27 MHz Tang Nano -> 2700;
  // 12 MHz iCEBreaker -> 1200) para que el timing PS/2 sea correcto en
  // cualquier placa. REPEAT_CYCLES = AV*3000 (~300 ms): tiempo antes de cada
  // repeticion del auto-repeat por hardware; suficiente para que un toque
  // corto no la alcance (toque = 1 input) y mantener si repita.
  peripheral_ps2 #(
`ifdef ICE_BREAKER
      .AV(12000000 / 10000),
      .REPEAT_CYCLES((12000000 / 10000) * 3000)
`else
      .AV(UART_CLK_FREQ / 10000),
      .REPEAT_CYCLES((UART_CLK_FREQ / 10000) * 3000)
`endif
    ) ps2_0 (
      .clk(clk),
      .reset(!cpu_resetn),
      .d_in(mem_wdata[15:0]),
      .cs(cs[4]),
      .addr(mem_addr[4:0]),
      .rd(rd),
      .wr(wr),
      .d_out(ps2_dout),
      .data_ps2(ps2_dat),
      .clk_ps2(ps2_clk),
      .interrupt_request(ps2_interrupt_request)
    );

`ifdef ICEBREAKER_I2C
  wire [31:0] i2c_dout;
  perip_i2c i2c_0 (
      .clk(clk), .reset(!cpu_resetn), .cs(cs[3]),
      .addr(mem_addr[15:0]), .d_in(mem_wdata), .wmask(mem_wmask),
      .rd(rd), .wr(wr), .d_out(i2c_dout), .scl(i2c_scl), .sda(i2c_sda)
  );
`elsif ICEBREAKER_I2S
  wire [31:0] i2s_dout;
  // I2S audio (Equipo I). Mapeado en 0x0046 (cs[6]) en este SoC.
  perip_i2s #(
      .FCIA_FPGA(12000000),
      .FS_AUDIO(44100)
    ) i2s_0 (
      .clk(clk),
      .rst(!cpu_resetn),
      .d_in(mem_wdata),
      .cs(cs[6]),
      .addr(mem_addr[3:0]),
      .rd(rd),
      .wr(wr),
      .d_out(i2s_dout),
      .i2s_bclk(i2s_bclk),
      .i2s_lrclk(i2s_lrclk),
      .i2s_sd(i2s_sd)
    );

`else
  wire [31:0] mouse_dout;
`ifdef ICE_BREAKER
  localparam MOUSE_CLK_MHZ = 12;
`else
  localparam MOUSE_CLK_MHZ = UART_CLK_FREQ / 1_000_000;
`endif
  peripheral_ps2_mouse_mmio #(.CLK_MHZ(MOUSE_CLK_MHZ)) mouse_0 (
      .clk(clk),
      .reset(!cpu_resetn),
      .d_in(mem_wdata),
      .wmask(mem_wmask),
      .cs(cs[7]),
      .addr(mem_addr[4:0]),
      .rd(rd),
      .wr(wr),
      .d_out(mouse_dout),
      .done(),
      .data_ps2(ps2_dat_m),
      .clk_ps2(ps2_clk_m)
  );

`endif
  wire [31:0] RAM_rdata;
  wire [14:0] ram_word_address = mem_addr[16:2];

`ifdef ICE_BREAKER
  ice40up5k_spram RAM (
      .clk  (clk),
      .wen  ({4{cs[0]}} & mem_wmask),
      .addr (ram_word_address),
      .wdata(mem_wdata),
      .rdata(RAM_rdata)
  );
`else
  bram #(
      .ADDR_WIDTH(11),
  ) RAM (
      .clk  (clk),
      .wen  ({4{cs[0]}} & mem_wmask),
      .addr (ram_word_address),
      .wdata(mem_wdata),
      .rdata(RAM_rdata)
  );
`endif

  wire [31:0] uart_dout;

  peripheral_uart #(
`ifdef ICE_BREAKER
      .clk_freq(12000000),
`else
      .clk_freq(UART_CLK_FREQ),
`endif
      .baud(UART_BAUD)
  ) per_uart (
      .clk(clk),
      .rst(!cpu_resetn),
      .d_in(mem_wdata),
      .cs(cs[5]),
      .addr(mem_addr[4:0]),
      .rd(rd),
      .wr(wr),
      .d_out(uart_dout),
      .uart_tx(TXD),
      .uart_rx(RXD),
      .ledout(LEDS)
  );

  hub75 #(
      .COLOR_BITS(4)
  ) hub75_display (
      .clk(clk),
      .rst(!cpu_resetn),
      .sel_hub75(cs[8]),
      .wstrb(wr),
      .wdata(mem_wdata),
      .r0(RGB0[0]),
      .g0(RGB0[1]),
      .b0(RGB0[2]),
      .r1(RGB1[0]),
      .g1(RGB1[1]),
      .b1(RGB1[2]),
      .addr(ROW),
      .clk_out(LP_CLK),
      .latch(LATCH),
      .oe(NOE)
  );

  // ============== Decodificador de direcciones ==============
  always @* begin
    if (flash_sel) cs = 10'b0000000000;
    else
      case (mem_addr[31:16])
        16'h0040: cs = 10'b0000100000; // UART
`ifdef ICEBREAKER_I2C
        16'h0046: cs = 10'b0000001000; // I2C
`elsif ICEBREAKER_I2S
        16'h0046: cs = 10'b0001000000; // I2S
`else
        16'h0044: cs = 10'b0010000000; // PS/2 mouse
`endif
        16'h0047: cs = 10'b0100000000; // HUB75
        16'h0048: cs = 10'b0000010000; // PS2
        16'h0049: cs=  10'b1000000000; // NES
        default:  cs = 10'b0000000001; // RAM
      endcase
  end

  // ============== MUX de lecturas hacia el RV32 ==============
  always @* begin
  if (flash_sel) mem_rdata = flash_rdata;
  else case (cs)
      10'b0000100000: mem_rdata = uart_dout;
`ifdef ICEBREAKER_I2C
      10'b0000001000: mem_rdata = i2c_dout;
`elsif ICEBREAKER_I2S
      10'b0001000000: mem_rdata = i2s_dout;
`else
      10'b0010000000: mem_rdata = mouse_dout;
`endif
      10'b0000010000: mem_rdata = ps2_dout;
      10'b1000000000: mem_rdata = nes_dout;
      default:       mem_rdata = RAM_rdata;
    endcase
  end

`ifdef BENCH
  always @(posedge clk) begin
    if (cs[5] & wr) begin
      $write("%c", mem_wdata[7:0]);
      $fflush(32'h8000_0001);
    end
  end
`endif

endmodule
