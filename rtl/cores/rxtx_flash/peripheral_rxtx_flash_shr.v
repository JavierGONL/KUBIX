// peripheral_rxtx_flash_shr: wrapper que conecta rxtx_flash_shr al bus del SoC.
// Sigue el estilo de perip_test.v del repo.
//
// Version CAMINO A (periferico para KUBIX): instancia el controlador con el
// shift >>1 (rxtx_flash_shr), que corrige el corrimiento de 1 bit de la Flash
// fisica W25Q16JV.
//
// Mapa de registros (base 0x4A0000 en KUBIX; cs nuevo a decodificar en SOC.v):
//   offset 0x00  ADDR  (W): la CPU escribe la direccion de 24 bits.
//                           escribir aqui DISPARA la lectura (init).
//   offset 0x04  DATA  (R): la CPU lee los 32 bits recibidos.
//   offset 0x08  DONE  (R): bit 0 = 1 cuando la lectura termino.
//                           la CPU hace POLLING de este bit antes de leer DATA.
//
// Por que polling: en este SoC mem_rbusy del CPU esta fijo en 1'b0, asi que
// la CPU NO se bloquea sola. Se sondea DONE, igual que el PS/2 / NES del repo.

module peripheral_rxtx_flash (
    input  wire        clk,
    input  wire        reset,
    input  wire [31:0] d_in,     // dato que escribe la CPU
    input  wire        cs,       // chip select (cs[3])
    input  wire [4:0]  addr,     // bits bajos de direccion
    input  wire        rd,
    input  wire        wr,
    output reg  [31:0] d_out,    // dato hacia la CPU
    output wire        rbusy,    // 1 = ocupado leyendo

                          // pines hacia la Flash SPI
    output wire        MOSI,
    output wire        SCLK,
    output wire        CS_flash,
    input  wire        MISO
);

    // ---- registros internos ----
    reg  [23:0] addr_reg;   // la direccion a leer (la escribe la CPU)
    reg         init;       // dispara la lectura (un pulso)
    wire [31:0] info;       // los 32 bits que lee el controlador
    wire        done;       // el controlador termino

    // ---- decodificador local ----
    // s[0] = ADDR (0x00), s[1] = DATA (0x04), s[2] = DONE (0x08)
    reg [2:0] s;
    always @(*) begin
        if (cs) begin
            case (addr)
                5'h00: s = 3'b001;   // ADDR
                5'h04: s = 3'b010;   // DATA
                5'h08: s = 3'b100;   // DONE
                default: s = 3'b000;
            endcase
        end else
            s = 3'b000;
    end

    // ---- escritura: la CPU escribe ADDR -> carga direccion y dispara init ----
    // init se SOSTIENE por nivel (como el mult del profe): sube al escribir
    // ADDR y se queda en 1 hasta que la lectura termina (done). La FSM lo
    // detecta por nivel.
    always @(posedge clk) begin
        if (reset) begin
            addr_reg <= 24'b0;
            init     <= 1'b0;
        end else begin
            if (cs && wr && s[0]) begin
                addr_reg <= d_in[23:0];  // carga la direccion
                init     <= 1'b1;        // dispara (sostenido)
            end else if (done) begin
                init     <= 1'b0;        // al terminar, suelta
            end
        end
    end

    // ---- bandera DONE persistente para el polling del C ----
    // El 'done' del controlador es un pulso; la CPU podria perderselo entre
    // dos sondeos. Por eso se guarda en una bandera que:
    //   - se LIMPIA al escribir ADDR (arranca una lectura nueva),
    //   - se PONE en 1 cuando el controlador termina (done),
    //   - se queda en 1 hasta la proxima peticion.
    reg done_flag;
    always @(posedge clk) begin
        if (reset)
            done_flag <= 1'b0;
        else if (cs && wr && s[0])
            done_flag <= 1'b0;   // nueva lectura: limpia
        else if (done)
            done_flag <= 1'b1;   // termino: marca listo
    end

    // ---- lectura: DATA (0x04) devuelve los 32 bits; DONE (0x08) la bandera ----
    always @(posedge clk) begin
        if (reset)
            d_out <= 32'b0;
        else if (cs) begin
            case (s)
                3'b010:  d_out <= info;                   // DATA: los 32 bits
                3'b100:  d_out <= {31'b0, done_flag};     // DONE: bit 0
                default: d_out <= 32'b0;
            endcase
        end
    end

    // ---- rbusy: ocupado mientras no termina ----
    assign rbusy = ~done;

    // ---- el nucleo: tu controlador CON shift >>1 (version placa) ----
    rxtx_flash_shr nucleo (
        .clk (clk),
        .init(init),
        .dato(addr_reg),
        .info(info),
        .done(done),
        .MOSI(MOSI),
        .SCLK(SCLK),
        .CS  (CS_flash),
        .MISO(MISO)
    );

endmodule
