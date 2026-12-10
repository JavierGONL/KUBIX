// control: la FSM, con el patron del profe (control_mult.v).
//
//   START : espera init (por NIVEL). Si init=1 -> RUN.
//   RUN   : start=1, lee. Cuando info_ready=1 -> DONE.
//   DONE  : done=1, se MANTIENE varios ciclos (contador), para que la CPU
//           alcance a ver done y leer el dato. Luego vuelve a START.
//
// init se detecta por NIVEL (no flanco), como el mult del profe.
// done sostenido ~29 ciclos (igual que el profe), para el handshake con la CPU.

module control (
    input  wire clk,
    input  wire init,        // orden de leer (por nivel)
    input  wire info_ready,  // los 32 bits ya llegaron
    output reg  start,       // activa el datapath
    output reg  done         // aviso de fin a la CPU (sostenido)
);

    localparam [1:0] S_START = 2'd0,
                     S_RUN   = 2'd1,
                     S_DONE  = 2'd2;

    reg [1:0] estado;
    reg [4:0] count;

    initial begin
        estado = S_START;
        start  = 1'b0;
        done   = 1'b0;
        count  = 5'd0;
    end

    always @(posedge clk) begin
        case (estado)
            S_START: begin
                start <= 1'b0;
                done  <= 1'b0;
                count <= 5'd0;
                if (init) estado <= S_RUN;   // init por NIVEL
            end
            S_RUN: begin
                start <= 1'b1;
                done  <= 1'b0;
                if (info_ready) estado <= S_DONE;
            end
            S_DONE: begin
                start <= 1'b1;               // start sigue en 1 (reinicio junto al salir)
                done  <= 1'b1;               // done SOSTENIDO
                count <= count + 5'd1;
                if (count > 5'd28) estado <= S_START;  // ~29 ciclos, luego reposo
            end
            default: estado <= S_START;
        endcase
    end

endmodule
