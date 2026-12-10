// rxtx_flash: el modulo de arriba. Une todas las piezas.
//
// Lee UN paquete de 32 bits de la Flash por peticion.
//
// Timing (clave del arranque):
//   - al subir start hay UN ciclo de preparacion: CS baja y el TX carga el
//     comando, pero el SCLK aun NO pulsa. Asi el PS ya tiene el dato antes
//     del primer flanco del SCLK (si no, la Flash lee basura).
//   - despues de cargar, el SCLK pulsa (invertido, para dar medio ciclo de
//     respiro: la Flash lee en la subida del SCLK = bajada del clk).
//   - MOSI sale combinacional del bit mas alto del PS (en tx32).

module rxtx_flash_shr (
    input  wire        clk,
    input  wire        init,
    input  wire [23:0] dato,
    output wire [31:0] info,
    output wire        done,
    output wire        MOSI,
    output wire        SCLK,
    output wire        CS,
    input  wire        MISO
);

    wire start;
    wire [5:0] q_env, q_rec;
    wire env_eq, env_gt, env_lt;
    wire rec_eq, rec_gt, rec_lt;

    wire [31:0] cmd_addr = {8'h03, dato};

    // ---- ciclo de preparacion ----
    // 'cargado' = 0 el primer ciclo tras start (carga, sin SCLK),
    //             1 despues (ya corre el SCLK y se envia).
    reg cargado;
    always @(posedge clk) begin
        if (!start) cargado <= 1'b0;
        else        cargado <= 1'b1;
    end

    // fases
    // El TX para de DESPLAZAR en a=b (32 exacto): envia 32 justos.
    wire enviando   = cargado & (q_env < 6'd32);
    // El contador de envio sigue contando un tick mas, hasta a>b (33).
    wire cont_env_en = cargado & (q_env < 6'd33);
    // La recepcion arranca cuando el envio PASO de 32 (a>b): un tick de respiro.
    wire recibiendo = (q_env > 6'd32) & (q_rec < 6'd32);
    wire dato_listo = (q_rec == 6'd32);

    // TX: carga en el ciclo de preparacion, desplaza mientras 'enviando'.
    wire tx_ld = start & ~cargado;
    wire tx_en = enviando;

    tx32 u_tx (
        .clk (clk), .ld(tx_ld), .en(tx_en),
        .din (cmd_addr), .mosi(MOSI)
    );

    // el contador cuenta un tick mas que el TX (hasta 33) para dar el respiro
    cont_env u_cont_env (
        .clk (clk), .en(cont_env_en), .clr(~start), .q(q_env)
    );

    compa u_compa_env (
        .a(q_env), .a_lt_b(env_lt), .a_eq_b(env_eq), .a_gt_b(env_gt)
    );

    // RX con enable. El dato llega corrido 1 bit a la izquierda en la
    // Flash real; se corrige desplazando info_raw 1 bit a la derecha.
    wire [31:0] info_raw;
    rx32 u_rx (
        .clk (clk), .en(recibiendo), .mr(~start),
        .miso(MISO), .q(info_raw)
    );
    assign info = {1'b0, info_raw[31:1]};  // >> 1 : corrige el corrimiento

    cont_rec u_cont_rec (
        .clk (clk), .en(recibiendo), .clr(~start), .q(q_rec)
    );

    compa u_compa_rec (
        .a(q_rec), .a_lt_b(rec_lt), .a_eq_b(rec_eq), .a_gt_b(rec_gt)
    );

    // ---- SCLK: invertido, con start, y SOLO cuando ya cargo ----
    assign SCLK = (~clk) & start & cargado;

    // ---- CS: activo en bajo ----
    assign CS = (~start) | dato_listo;

    // ---- FSM ----
    control u_control (
        .clk(clk), .init(init), .info_ready(dato_listo),
        .start(start), .done(done)
    );

endmodule
